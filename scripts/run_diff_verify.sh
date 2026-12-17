#!/usr/bin/env bash
# Differential trace verification: Spike vs C-Class RTL for rv64ui-p-* suite.
# Usage: bash scripts/run_diff_verify.sh [--one <test-name>]

set -uo pipefail

RTL_DIR=${RTL_DIR:-$HOME/c-class-gh}
SPIKE=${SPIKE:-$HOME/riscv-isa-sim/build/spike}
TESTS_DIR=${TESTS_DIR:-$HOME/riscv-tests/isa}
RESULTS_DIR=${RESULTS_DIR:-/tmp/diff_verify}

cd "$RTL_DIR" || { echo "RTL_DIR not found: $RTL_DIR"; exit 1; }
mkdir -p "$RESULTS_DIR"

echo "=== Compile ==="
[ -f boot.LSB ] || bash scripts/gen_boot.sh
iverilog -g2012 -s tb_top -o /tmp/sim tb_top.v build/hw/verilog/*.v \
  common_verilog/bram_1rw_rf.v common_verilog/bram_1rw_rf_load.v || {
    echo "iverilog failed"; exit 1; }

if [ "${1:-}" = "--one" ] && [ -n "${2:-}" ]; then
  TESTS=("$2")
else
  mapfile -t TESTS < <(ls "$TESTS_DIR"/rv64ui-p-* | xargs -n1 basename)
fi

PASS=0; FAIL=0; SKIP=0
FAILED_TESTS=()

for name in "${TESTS[@]}"; do
  if [ "$name" = "rv64ui-p-ma_data" ]; then
    echo "[SKIP] $name (documented misaligned-trap exception)"
    SKIP=$((SKIP+1)); continue
  fi

  elf="$TESTS_DIR/$name"
  [ -f "$elf" ] || { echo "[SKIP] $name (ELF missing)"; SKIP=$((SKIP+1)); continue; }

  printf "%-28s " "$name"

  # Resolve per-test tohost address (default 0x80001000)
  TOHOST_HEX=$(riscv64-unknown-elf-nm "$elf" 2>/dev/null \
      | awk '$3=="tohost" {print $1; exit}')
  if [ -z "${TOHOST_HEX:-}" ]; then
    TOHOST_HEX="80001000"
  fi
  TOHOST_HEX=$(echo "$TOHOST_HEX" | sed 's/^0*//')
  [ -z "$TOHOST_HEX" ] && TOHOST_HEX="0"
  TOHOST_HEX=$(printf "%016s" "$TOHOST_HEX" | tr ' ' '0')
  TOHOST_ADDR="0x${TOHOST_HEX}"

  # Spike golden log
  if ! "$SPIKE" --isa=rv64gc --log-commits "$elf" \
       > "$RESULTS_DIR/${name}.spike.log" 2>&1; then
    echo "SPIKE_FAIL"
    FAIL=$((FAIL+1)); FAILED_TESTS+=("$name:spike")
    continue
  fi

  # Pack ELF into code.mem
  if ! python3 scripts/pack_mem.py --from-elf "$elf" > code.mem \
       2>"$RESULTS_DIR/${name}.pack.err"; then
    echo "PACK_FAIL"
    FAIL=$((FAIL+1)); FAILED_TESTS+=("$name:pack")
    continue
  fi
  if [ ! -s code.mem ]; then
    echo "PACK_EMPTY"
    FAIL=$((FAIL+1)); FAILED_TESTS+=("$name:pack_empty")
    continue
  fi

  rm -f rtl.dump
  vvp /tmp/sim +rtldump +tohost_addr=$TOHOST_HEX \
      > "$RESULTS_DIR/${name}.vvp.out" 2>&1
  if [ ! -f rtl.dump ]; then
    echo "VVP_FAIL"
    FAIL=$((FAIL+1)); FAILED_TESTS+=("$name:vvp"); continue
  fi

  if python3 scripts/compare_spike.py \
       "$RESULTS_DIR/${name}.spike.log" rtl.dump \
       --stop-at-tohost --tohost-addr "$TOHOST_ADDR" \
       > "$RESULTS_DIR/${name}.cmp.out" 2>&1; then
    echo "PASS"
    PASS=$((PASS+1))
  else
    echo "FAIL"
    FAIL=$((FAIL+1)); FAILED_TESTS+=("$name:compare")
  fi
done

echo
echo "=== Summary ==="
echo "PASS=$PASS  FAIL=$FAIL  SKIP=$SKIP  (total $((PASS+FAIL+SKIP)))"
if [ ${#FAILED_TESTS[@]} -gt 0 ]; then
  echo "Failed:"
  printf "  %s\n" "${FAILED_TESTS[@]}"
  exit 1
fi
exit 0
