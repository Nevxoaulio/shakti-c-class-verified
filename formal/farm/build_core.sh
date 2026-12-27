#!/bin/bash
# Build one formal core directory  <RF>/cores/<name>  from the project RTL.
# usage: build_core.sh <project src dir> <riscv-formal dir> <core name> <variant: base|m|c>
# Nothing in the project tree is modified: every patched file is a copy.
set -euo pipefail
PROJ=$(cd "$1" && pwd); RF=$(cd "$2" && pwd); CORE=$3; VAR=${4:-base}
FARM=$(cd "$(dirname "$0")/.." && pwd)
D=$RF/cores/$CORE
[ -d "$PROJ/build/hw/verilog" ] || { echo "no $PROJ/build/hw/verilog"; exit 2; }
rm -rf "$D"; mkdir -p "$D/hw_nobram"

cp "$FARM/formal/core/wrapper.sv" "$FARM/formal/core/bram_stub.sv" "$D/"

# 1. generated RTL (real BRAM models and the 10k-line FPU are replaced by stubs)
for f in "$PROJ"/build/hw/verilog/*.v; do
  b=$(basename "$f")
  case "$b" in
    *[bB][rR][aA][mM]*) ;;
    mkfpu_bsvfloat.v) ;;
    *) cp "$f" "$D/hw_nobram/$b" ;;
  esac
done

# 2. formal stubs
for pair in mkbpu:mkbpu_stub mkfpu:mkfpu_stub mkregisterfile:mkregisterfile_stub \
            mkcombo_mul:mkcombo_mul_stub mkrestoring_div:mkrestoring_div_stub; do
  mod=${pair%%:*}; stub=${pair##*:}
  cp "$FARM/formal/core/$stub.v" "$D/hw_nobram/$mod.v"
done
[ "$VAR" = "m" ] && bash "$FARM/farm/gen_m_stubs.sh" "$D/hw_nobram"

# 3. formal-only reset shortcut (skip the 512-cycle internal reset counter)
sed -i "s/rg_reset_cycle <= \`BSV_ASSIGNMENT_DELAY 10'd0;/rg_reset_cycle <= \`BSV_ASSIGNMENT_DELAY 10'd511;/" "$D/hw_nobram/mkriscv.v"
sed -i "s/rg_reset_cycle = 10'h2AA;/rg_reset_cycle = 10'd511;/" "$D/hw_nobram/mkriscv.v"
grep -q "10'd511" "$D/hw_nobram/mkriscv.v" || { echo "reset patch failed"; exit 3; }

# 4. symbolic initial registers (port threading)
python3 "$FARM/farm/patch_symreg.py" "$D/hw_nobram"

# 5. C-extension wrapper variant
[ "$VAR" = "c" ] && python3 "$FARM/farm/patch_c.py" "$D/wrapper.sv"
[ "$VAR" = "mut" ] && python3 "$FARM/farm/mutate.py" "$D/hw_nobram"

# 6. check configurations -> riscv-formal check directories
for cfg in "$FARM"/formal/config/${CORE}__*.cfg; do
  [ -e "$cfg" ] || continue
  name=$(basename "$cfg" .cfg); name=${name#${CORE}__}
  cp "$cfg" "$D/$name.cfg"
  ( cd "$D" && python3 "$RF/checks/genchecks.py" "$name" | tail -1 )
done
echo "core $CORE ($VAR) ready: $D"
