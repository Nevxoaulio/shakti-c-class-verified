#!/usr/bin/env bash
set -euo pipefail

ITERS="${1:-100}"
COREMARK_DIR="${COREMARK_DIR:-$HOME/coremark}"
C_CLASS_DIR="${C_CLASS_DIR:-$HOME/c-class-gh}"
THIS_DIR="$(cd "$(dirname "$0")" && pwd)"

CC=riscv64-unknown-elf-gcc
OBJDUMP=riscv64-unknown-elf-objdump
NM=riscv64-unknown-elf-nm

CFLAGS_ARR=(
  -march=rv64gc
  -mabi=lp64d
  -mcmodel=medany
  -Wl,--no-warn-rwx-segments
  -O2
  -ffunction-sections
  -fdata-sections
  -nostdlib
  -nostartfiles
  -fno-builtin
  -fno-tree-loop-distribute-patterns
  -I"$THIS_DIR"
)

DEFS_ARR=(
  -DPERFORMANCE_RUN=1
  -DITERATIONS=$ITERS
  '-DFLAGS_STR="rv64gc -mabi=lp64d -O2 (bare-metal)"'
)

SRCS=(
  "$COREMARK_DIR/core_main.c"
  "$COREMARK_DIR/core_list_join.c"
  "$COREMARK_DIR/core_matrix.c"
  "$COREMARK_DIR/core_state.c"
  "$COREMARK_DIR/core_util.c"
  "$THIS_DIR/core_portme.c"
  "$THIS_DIR/ee_printf.c"
  "$THIS_DIR/libc_stub.c"
  "$THIS_DIR/cvt.c"
  "$THIS_DIR/start.S"
)

echo "[build] compiling CoreMark (ITERATIONS=$ITERS) ..."
$CC "${CFLAGS_ARR[@]}" "${DEFS_ARR[@]}" -I"$COREMARK_DIR" \
    -T "$THIS_DIR/link.ld" -o "$THIS_DIR/coremark.elf" "${SRCS[@]}"
echo "[build] ELF: $THIS_DIR/coremark.elf"
$OBJDUMP -h "$THIS_DIR/coremark.elf" | grep -E '\.text|\.data|\.bss|\.tohost' | head -20

TOHOST_HEX=$($NM "$THIS_DIR/coremark.elf" | awk '$3=="tohost" {print $1; exit}')
if [ -z "${TOHOST_HEX:-}" ]; then
    echo "[build] ERROR: tohost symbol not found"; exit 1
fi
echo "[build] tohost = 0x${TOHOST_HEX}"

if [ "${BUILD_ONLY:-0}" = "1" ]; then
    echo "[build] BUILD_ONLY=1 — skipping sim"
    exit 0
fi

cd "$C_CLASS_DIR"
python3 scripts/pack_mem.py --from-elf "$THIS_DIR/coremark.elf" > code.mem
echo "[build] code.mem written ($(wc -l < code.mem) lines)"

# Rebuild sim if missing or stale (tb_top.v or any verilog newer than /tmp/sim)
NEED_BUILD=0
if [ ! -f /tmp/sim ]; then
    NEED_BUILD=1
elif [ tb_top.v -nt /tmp/sim ]; then
    NEED_BUILD=1
elif [ -n "$(find build/hw/verilog -name '*.v' -newer /tmp/sim 2>/dev/null | head -1)" ]; then
    NEED_BUILD=1
fi
if [ "$NEED_BUILD" = "1" ]; then
    echo "[run] building sim (stale or missing)..."
    [ -f boot.LSB ] || bash scripts/gen_boot.sh
    iverilog -g2012 -s tb_top -o /tmp/sim tb_top.v build/hw/verilog/*.v \
        common_verilog/bram_1rw_rf.v common_verilog/bram_1rw_rf_load.v
fi

LOG="$THIS_DIR/coremark.log"
echo "[run] vvp /tmp/sim +rtldump +tohost_addr=$TOHOST_HEX  (log -> $LOG)"
rm -f rtl.dump
vvp /tmp/sim +rtldump +tohost_addr=$TOHOST_HEX | tee "$LOG"
echo "[run] done. Log: $LOG"
