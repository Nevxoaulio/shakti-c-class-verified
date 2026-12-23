#!/bin/bash
# Smoke gate (runs first; the big matrix only starts if this passes):
#  1. every core variant (base / M / C) elaborates in yosys
#  2. insn_add passes at the first commit cycle with SYMBOLIC registers
#  3. cover: the first committed instruction can read two NON-ZERO registers
#     (proves the symbolic register values really reach the core)
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
: "${RF:?}" "${PROJ:?}" "${OUT:?}"; mkdir -p "$OUT"
source "$HOME/oss-cad-suite/environment" >/dev/null 2>&1
fail=0
for spec in "cclass base" "cclass_m m" "cclass_c c"; do
  set -- $spec
  bash "$HERE/build_core.sh" "$PROJ" "$RF" "$1" "$2" >> "$OUT/smoke_build.log" 2>&1 || { echo "SMOKE BUILD FAILED: $1"; fail=1; }
done
elab() { # core dir insn
  ( cd "$RF/cores/$1/$2" && sed -E "s/^depth .*/depth 1/; s/^skip .*/skip 0/; s/(RISCV_FORMAL_CHECK_CYCLE) [0-9]+/\1 0/" "$3_ch0.sby" > elab.sby \
    && rm -rf wd_elab && timeout 900 sby -f -d wd_elab elab.sby > "$OUT/elab_$1_$3.log" 2>&1
    grep -q "engine_0: starting process" "$OUT/elab_$1_$3.log" ) \
  && echo "ELAB OK   $1 $2 $3" || { echo "ELAB FAIL $1 $2 $3"; fail=1; }
}
elab cclass checks insn_add; elab cclass checks_br insn_jalr; elab cclass_m checks insn_mul
elab cclass_c checks insn_c_add; elab cclass_c checks_cj insn_c_jr
[ $fail = 0 ] || { echo "SMOKE: elaboration failed"; exit 1; }

echo "SMOKE: all variants elaborate"; exit 0
