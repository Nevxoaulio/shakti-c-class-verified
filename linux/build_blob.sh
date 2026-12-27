#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FDT="$ROOT/linux/c-class.dtb"
IMAGE="$ROOT/linux/Image.initramfs"

cd ~/opensbi
make -j4 PLATFORM=generic CROSS_COMPILE=riscv64-unknown-elf- \
    FW_FDT_PATH="$FDT" FW_PAYLOAD_PATH="$IMAGE" \
    FW_TEXT_START=0x80000000 FW_PIC=n

cd "$ROOT"
python3 scripts/pack_mem.py --from-elf \
    ~/opensbi/build/platform/generic/firmware/fw_payload.elf > code.mem
echo "Built code.mem ($(wc -l < code.mem) lines)"
