#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
python3 ai_accel/scripts/gen_lut.py
python3 ai_accel/scripts/gen_model.py
mkdir -p ai_accel/build ai_accel/evidence
verilator --sv --timing --binary --top-module tb_ai_accel \
  -Wno-fatal \
  ai_accel/rtl/mac_array.sv ai_accel/rtl/activation_lut.sv \
  ai_accel/rtl/ai_accel_top.sv ai_accel/tb/tb_ai_accel.sv \
  --Mdir ai_accel/build/obj -o ai_accel_sim 2>&1 | tee ai_accel/evidence/verilator_build.log
./ai_accel/build/obj/ai_accel_sim 2>&1 | tee ai_accel/evidence/ai_accel_sim.log
