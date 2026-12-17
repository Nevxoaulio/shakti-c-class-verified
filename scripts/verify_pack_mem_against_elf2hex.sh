#!/usr/bin/env bash
# Cross-validate scripts/pack_mem.py against SiFive's elf2hex (if installed).
#
# elf2hex is an OPTIONAL external tool — it is NOT vendored into this repo.
# It is used only to confirm that pack_mem.py produces byte-identical output.
#
# Install (outside this repo):
#   git clone https://github.com/sifive/elf2hex ~/elf2hex
#   cd ~/elf2hex && autoreconf -i && ./configure --target=riscv64-unknown-elf \
#     && make && make install
#
# Usage:
#   scripts/verify_pack_mem_against_elf2hex.sh [path/to/elf2hex]
#
# Exits 0 if pack_mem.py output == elf2hex output, 1 otherwise, 3 if
# elf2hex is not found (skip — not a failure).

set -u
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ELF2HEX="${1:-$HOME/elf2hex/elf2hex}"
TEST_ELF="${TEST_ELF:-$HOME/riscv-tests/isa/rv64ui-p-add}"

if [ ! -x "$ELF2HEX" ]; then
  echo "SKIP: elf2hex not found at $ELF2HEX"
  echo "      This is OPTIONAL — pack_mem.py is the canonical tool in this repo."
  exit 3
fi

if [ ! -f "$TEST_ELF" ]; then
  echo "SKIP: test ELF not found at $TEST_ELF"
  exit 3
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 1. elf2hex
"$ELF2HEX" --bit-width 64 --input "$TEST_ELF" --output "$TMP/elf2hex.hex" || {
  echo "FAIL: elf2hex returned non-zero"; exit 1; }

# 2. pack_mem.py (strip the @00000000 header line)
python3 "$REPO_DIR/scripts/pack_mem.py" --from-elf "$TEST_ELF" \
  | tail -n +2 > "$TMP/packmem.hex"

# 3. Compare
if diff -q "$TMP/elf2hex.hex" "$TMP/packmem.hex" >/dev/null; then
  LINES=$(wc -l < "$TMP/elf2hex.hex")
  echo "IDENTICAL: pack_mem.py == elf2hex ($LINES lines, 64-bit words)"
  exit 0
else
  echo "MISMATCH:"
  diff -u "$TMP/elf2hex.hex" "$TMP/packmem.hex" | head -40
  exit 1
fi
