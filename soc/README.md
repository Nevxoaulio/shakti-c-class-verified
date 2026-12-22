# Bharat Edge-AI SoC (soc/)

## Build/run (fallback integration)
- Existing Verilator binary: obj_dir/VmkTbSoc (built from BSV-generated RTL)
- Testbench reference: soc/tb/tb_top.v (instantiates mkTbSoc)
- Smoke script: soc/scripts/smoke_soc.sh
Run:
    bash soc/scripts/smoke_soc.sh
Log: soc/evidence/soc_smoke.log

## Architecture
See soc/ARCHITECTURE.md. Wrapper/swap boundary in soc/rtl/.
