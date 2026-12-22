#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/../.."
OUT=compliance/act-rv32/spike_diff_rv32.log
mkdir -p compliance/act-rv32
: > "$OUT"

{
  echo "== Spike rv32 differential =="

  # Prefer a real terminating rv32 test (has tohost store + $finish-like end)
  TEST_DIR="${RISCV_TESTS:-$HOME/riscv-tests}/isa"
  ELF=""
  if [ -d "$TEST_DIR" ]; then
    ELF=$(ls "$TEST_DIR"/rv32ui-p-add 2>/dev/null | head -1)
  fi
  if [ -z "$ELF" ]; then
    echo "no rv32ui-p-* test binary found under $TEST_DIR"
    echo "SKIPPED (need riscv-tests rv32 build, terminating tohost=0 programs)"
    echo
    echo "Note: demo ELFs (software/build/*.elf) are infinite-loop firmware and"
    echo "do NOT terminate; running spike on them would hang. Use a terminating"
    echo "test ELF, not a demo."
    exit 0
  fi

  echo "ELF: $ELF"
  timeout 30 spike --isa=rv32imac --log-commits "$ELF" \
      > compliance/act-rv32/spike_run.log 2>&1 || true
  echo "spike log lines: $(wc -l < compliance/act-rv32/spike_run.log)"

  if [ -x obj_dir/VmkTbSoc_rv32 ] && [ -f rtl.dump ]; then
    python3 scripts/compare_spike.py compliance/act-rv32/spike_run.log rtl.dump --stop-at-tohost || true
  else
    echo "NO_RV32_RTL_DUMP -- need RV32 core build + run to produce rtl.dump"
    echo "SKIPPED"
  fi
} | tee "$OUT"
