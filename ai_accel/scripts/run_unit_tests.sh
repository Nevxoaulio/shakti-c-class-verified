#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p ai_accel/evidence ai_accel/build
python3 ai_accel/scripts/gen_lut.py
verilator --sv --timing --binary --top-module tb_mac_array_unit \
  -Wno-fatal ai_accel/rtl/mac_array.sv ai_accel/tb/tb_mac_array_unit.sv \
  --Mdir ai_accel/build/mac_unit -o mac_unit_sim 2>&1 | tee ai_accel/evidence/mac_unit_build.log
./ai_accel/build/mac_unit/mac_unit_sim 2>&1 | tee ai_accel/evidence/mac_unit_sim.log
verilator --sv --timing --binary --top-module tb_activation_lut_unit \
  -Wno-fatal ai_accel/rtl/activation_lut.sv ai_accel/tb/tb_activation_lut_unit.sv \
  --Mdir ai_accel/build/lut_unit -o lut_unit_sim 2>&1 | tee ai_accel/evidence/lut_unit_build.log
./ai_accel/build/lut_unit/lut_unit_sim 2>&1 | tee ai_accel/evidence/lut_unit_sim.log
