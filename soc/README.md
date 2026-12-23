# Bharat Edge-AI SoC (soc/)

Status: v3.0.0 reference platform.

## Architecture
- soc/ARCHITECTURE.md: block diagram, memory map, Zone B CSR maps, AI accelerator spec, security architecture.
- Core swap boundary: soc/rtl/core_wrapper.sv and soc/rtl/top.sv.
- C-DAC VEGA ET1031 is the production target; RTL is not in this repo, so swap-in is a wrapper change when available.

## C32 RV32IMAC build
- Build script: soc/scripts/build_c32_rv32.sh
- Local Verilator binary after build: obj_dir/VmkTbSoc_rv32
- Build evidence: soc/evidence/c32_build6.log

## Smoke/test
- Testbench wrapper: soc/tb/tb_top.v
- Smoke script: soc/scripts/smoke_soc.sh
- Smoke log: soc/evidence/soc_smoke.log
