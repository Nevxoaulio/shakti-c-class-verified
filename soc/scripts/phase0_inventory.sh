#!/usr/bin/env bash
# Phase 0 inventory — Bharat Edge-AI SoC Reference Platform
set -uo pipefail
REPO="${REPO:-$HOME/c-class-gh}"
OUT="$REPO/soc/phase0_evidence"
mkdir -p "$OUT"
cd "$REPO"
hr() { printf '\n===== %s =====\n' "$1"; }

hr "0. Repo state"
{ git branch --show-current; git log --oneline -5; git status --porcelain; git tag --sort=-creatordate | head -15; } | tee "$OUT/00_repo_state.txt"

hr "1. VEGA / ET1031 / Shakti RTL"
{ find . -path ./.git -prune -o \( -iname '*vega*' -o -iname '*et1031*' -o -iname '*shakti*' \) -print 2>/dev/null
  echo "--- vendor/ ---";  ls -la vendor 2>/dev/null   || echo "no vendor/"
  echo "--- devices/ ---"; ls -la devices 2>/dev/null  || echo "no devices/"
  echo "--- hardware/ ---"; ls -la hardware 2>/dev/null || echo "no hardware/"
  echo "--- top-level ---"; ls -la; } | tee "$OUT/01_vega.txt"

hr "2. ASTRA peripherals"
{ find . -path ./.git -prune -o -iname '*astra*' -print 2>/dev/null
  for d in uart clint spi i2c pwm can timer gpio; do
    find . -path ./.git -prune -o -iname "*$d*" -print 2>/dev/null | head -40
  done; } | tee "$OUT/02_astra.txt"

hr "3. Zone B IP (RO-PUF, AES-GCM, ECC-P256, BCH)"
{ find . -path ./.git -prune -o \( -iname '*puf*' -o -iname '*aes*' -o -iname '*ecc*' -o -iname '*bch*' -o -iname '*trng*' -o -iname '*rot*' -o -iname '*secure*boot*' \) -print 2>/dev/null
  echo "--- security/ tree ---"; ls -laR security 2>/dev/null | head -120; } | tee "$OUT/03_zone_b.txt"

hr "4. NEX-RV1 / Zone B / ET1031 references"
{ grep -rIn --exclude-dir=.git -E 'NEX.?RV1|Zone.?B|ET1031|VEGA|ChipIN|C-DAC' . 2>/dev/null | head -200; } | tee "$OUT/04_docs_refs.txt"

hr "5. DLI / ChipIN / EDA grid artefacts"
{ find . -path ./.git -prune -o \( -iname '*dli*' -o -iname '*chipin*' -o -iname '*eda*' -o -iname '*pdk*' -o -iname '*mpw*' \) -print 2>/dev/null
  echo "--- docs/ listing ---"; ls -la docs 2>/dev/null
  echo "--- PDFs ---"; find . -path ./.git -prune -o -iname '*.pdf' -print 2>/dev/null | head -40; } | tee "$OUT/05_dli_chipin.txt"

hr "6. Reusable verification harness (v2.2.0)"
{ echo "--- compliance/act ---"; ls -laR compliance/act 2>/dev/null | head -80
  echo "--- bench/coremark ---"; ls -la bench/coremark 2>/dev/null
  echo "--- security/pmp_demo ---"; ls -la security/pmp_demo 2>/dev/null
  echo "--- VERIFICATION_METHODOLOGY.md head ---"; head -60 docs/VERIFICATION_METHODOLOGY.md 2>/dev/null
  echo "--- V230_RTL_CHANGES.md head ---"; head -60 docs/V230_RTL_CHANGES.md 2>/dev/null; } | tee "$OUT/06_harness.txt"

hr "7. Toolchain presence (host)"
{ for t in riscv64-unknown-elf-gcc verilator iverilog yosys sby bsc spike; do
    printf '%-28s' "$t"; command -v "$t" || echo "MISSING"; done
  ls -la "$HOME/sail/bin/sail_riscv_sim" 2>/dev/null || echo "sail MISSING"
  ls -la "$HOME/act/.venv/bin/act" 2>/dev/null || echo "act MISSING"
  ls -la "$HOME/vtb/obj/Vtb_top" 2>/dev/null || echo "Vtb_top MISSING"
  ls -la "$HOME/coremark" 2>/dev/null | head -3
  ls -la "$HOME/riscv-isa-sim/build/spike" 2>/dev/null || echo "spike MISSING"; } | tee "$OUT/07_toolchain.txt"

echo; echo "Evidence written to: $OUT"
