#!/usr/bin/env bash
# Build CoreMark for Shakti C-Class, pack into code.mem, run on the tb_top sim.
# Usage: bash bench/coremark/build_and_run.sh [ITERATIONS]
set -euo pipefail

ITERS="${1:-100}"
COREMARK_DIR="${COREMARK_DIR:-$HOME/coremark}"
C_CLASS_DIR="${C_CLASS_DIR:-$HOME/c-class-gh}"
THIS_DIR="$(cd "$(dirname "$0")" && pwd)"
PORT_STAGE="$COREMARK_DIR/port_ccalss"

CC=riscv64-unknown-elf-gcc
OBJDUMP=riscv64-unknown-elf-objdump
NM=riscv64-unknown-elf-nm

ARCH="-march=rv64gc -mabi=lp64d"
OPT="-O2"
CFLAGS="$ARCH $OPT -ffunction-sections -fdata-sections -nostdlib -nostartfiles"
DEFS="-DPERFORMANCE_RUN=1 -DITERATIONS=$ITERS -DFLAGS_STR=\"$ARCH $OPT\""

# --- stage port files ---
mkdir -p "$PORT_STAGE"
cp "$THIS_DIR/core_portme.c" "$THIS_DIR/core_portme.h" "$PORT_STAGE/"
cp "$COREMARK_DIR/barebones/ee_printf.c" "$COREMARK_DIR/barebones/cvt.c" "$PORT_STAGE/"

# --- compile ---
SRCS=(
  "$COREMARK_DIR/core_main.c"
  "$COREMARK_DIR/core_list_join.c"
  "$COREMARK_DIR/core_matrix.c"
  "$COREMARK_DIR/core_state.c"
  "$COREMARK_DIR/core_util.c"
  "$PORT_STAGE/core_portme.c"
  "$PORT_STAGE/ee_printf.c"
  "$PORT_STAGE/cvt.c"
  "$THIS_DIR/start.S"
)
echo "[build] compiling CoreMark (ITERATIONS=$ITERS) ..."
$CC $CFLAGS $DEFS -I"$PORT_STAGE" -I"$COREMARK_DIR" \
    -T "$THIS_DIR/link.ld" -o "$THIS_DIR/coremark.elf" "${SRCS[@]}"
echo "[build] ELF: $THIS_DIR/coremark.elf"
$OBJDUMP -h "$THIS_DIR/coremark.elf" | grep -E '\.text|\.data|\.bss|\.tohost' | head -20

# --- resolve tohost address ---
TOHOST_HEX=$($NM "$THIS_DIR/coremark.elf" | awk '$3=="tohost" {print $1; exit}')
if [ -z "${TOHOST_HEX:-}" ]; then
    echo "[build] ERROR: tohost symbol not found"; exit 1
fi
TOHOST_ADDR="0x${TOHOST_HEX}"
echo "[build] tohost = $TOHOST_ADDR"

# --- pack into code.mem ---
cd "$C_CLASS_DIR"
python3 scripts/pack_mem.py --from-elf "$THIS_DIR/coremark.elf" > code.mem
echo "[build] code.mem written ($(wc -l < code.mem) lines)"

# --- ensure sim is built ---
if [ ! -f /tmp/sim ]; then
    echo "[run] building sim..."
    [ -f boot.LSB ] || bash scripts/gen_boot.sh
    iverilog -g2012 -s tb_top -o /tmp/sim tb_top.v build/hw/verilog/*.v \
        common_verilog/bram_1rw_rf.v common_verilog/bram_1rw_rf_load.v
fi

# --- run ---
LOG="$THIS_DIR/coremark.log"
echo "[run] vvp /tmp/sim +rtldump +tohost_addr=$TOHOST_ADDR  (log -> $LOG)"
rm -f rtl.dump
vvp /tmp/sim +rtldump +tohost_addr=$TOHOST_HEX | tee "$LOG"
echo "[run] done. Log: $LOG"
