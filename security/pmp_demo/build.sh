#!/usr/bin/env bash
set -euo pipefail
THIS_DIR="$(cd "$(dirname "$0")" && pwd)"
C_CLASS_DIR="${C_CLASS_DIR:-$HOME/c-class-gh}"
riscv64-unknown-elf-gcc -march=rv64gc -mabi=lp64d -mcmodel=medany -O2 -nostdlib -nostartfiles \
    -T "$THIS_DIR/link.ld" -o "$THIS_DIR/pmp_demo.elf" "$THIS_DIR/pmp_demo.S"
riscv64-unknown-elf-objdump -h "$THIS_DIR/pmp_demo.elf" | grep -E '\.(text|data|bss|tohost)'
TOHOST_HEX=$(riscv64-unknown-elf-nm "$THIS_DIR/pmp_demo.elf" | awk '$3=="tohost"{print $1; exit}')
echo "tohost = 0x$TOHOST_HEX"
cd "$C_CLASS_DIR"
python3 scripts/pack_mem.py --from-elf "$THIS_DIR/pmp_demo.elf" > code.mem
echo "code.mem: $(wc -l < code.mem) lines"
