#!/bin/bash
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
RFORMAL="${RFORMAL:-$HOME/riscv-formal}"
CORE_DIR="$RFORMAL/cores/c-class"
TARGET="${1:-insn_add_ch0}"

[ -d "$RFORMAL" ] || { echo "ERROR: $RFORMAL not found"; exit 2; }
[ -d "$REPO/build/hw/verilog" ] || { echo "ERROR: build/hw/verilog not found"; exit 2; }

rm -rf "$CORE_DIR"
mkdir -p "$CORE_DIR/hw_nobram" "$CORE_DIR/hw_ref"

ln -s "$REPO/formal/core/wrapper.sv"   "$CORE_DIR/wrapper.sv"
ln -s "$REPO/formal/core/bram_stub.sv" "$CORE_DIR/bram_stub.sv"
ln -s "$REPO/formal/config/checks.cfg" "$CORE_DIR/checks.cfg"

for f in "$REPO/build/hw/verilog"/*.v; do
    b=$(basename "$f")
    case "$b" in
        *[bB][rR][aA][mM]*) ;;
        mkfpu_bsvfloat.v) ;;  # skip 10k-line FPU
        *) ln -sf "$f" "$CORE_DIR/hw_nobram/$b" ;;
    esac
done

# Swap heavy modules with formal stubs
for pair in "mkbpu:mkbpu_stub" "mkfpu:mkfpu_stub" "mkregisterfile:mkregisterfile_stub" \
            "mkcombo_mul:mkcombo_mul_stub" "mkrestoring_div:mkrestoring_div_stub"; do
    mod="${pair%%:*}"; stub="${pair##*:}"
    rm -f "$CORE_DIR/hw_nobram/${mod}.v"
    cp "$REPO/formal/core/${stub}.v" "$CORE_DIR/hw_nobram/${mod}.v"
done

# Formal-only patch: rg_reset_cycle starts at 508 instead of 0 (skip 512-cycle reset)
rm -f "$CORE_DIR/hw_nobram/mkriscv.v"
cp "$REPO/build/hw/verilog/mkriscv.v" "$CORE_DIR/hw_nobram/mkriscv.v"
sed -i "s/rg_reset_cycle <= \`BSV_ASSIGNMENT_DELAY 10'd0;/rg_reset_cycle <= \`BSV_ASSIGNMENT_DELAY 10'd511;/" "$CORE_DIR/hw_nobram/mkriscv.v"
sed -i "s/rg_reset_cycle = 10'h2AA;/rg_reset_cycle = 10'd511;/" "$CORE_DIR/hw_nobram/mkriscv.v"

ln -sf "$REPO/common_verilog"/*.v "$CORE_DIR/hw_ref/" 2>/dev/null || true
for f in "$REPO/build/hw/verilog"/BRAM*.v "$REPO/build/hw/verilog"/bram*.v; do
    [ -e "$f" ] || continue
    b=$(basename "$f")
    [ -e "$CORE_DIR/hw_ref/$b" ] || ln -sf "$f" "$CORE_DIR/hw_ref/$b"
done

cd "$CORE_DIR"
python3 ../../checks/genchecks.py
echo "Generated $(ls checks/*.sby | wc -l) checks."

if [ "$TARGET" = "gen" ]; then echo "gen only."; exit 0; fi
if [ ! -f "checks/${TARGET}.sby" ]; then
    echo "ERROR: checks/${TARGET}.sby not found."; ls checks/ | head; exit 3
fi
cd checks
sby -f "${TARGET}.sby"
