#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
command -v iverilog >/dev/null || { echo "Install iverilog"; exit 1; }
[ -f build/hw/verilog/mkTbSoc.v ] || { echo "Run make generate_verilog first"; exit 1; }
[ -f boot.LSB ] || ./scripts/gen_boot.sh
iverilog -g2012 -s tb_top -o /tmp/sim tb_top.v build/hw/verilog/*.v \
  common_verilog/bram_1rw_rf.v common_verilog/bram_1rw_rf_load.v
timeout 60 vvp /tmp/sim +rtldump > /tmp/sim.log 2>&1 || true
echo "rtl.dump lines: $(wc -l < rtl.dump)"
head -12 rtl.dump
