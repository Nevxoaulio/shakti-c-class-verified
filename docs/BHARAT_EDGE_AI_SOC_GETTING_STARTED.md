# Bharat Edge-AI SoC -- Getting Started (v3.0.0)

1. Architecture: soc/ARCHITECTURE.md
2. Edge-AI accelerator test: bash ai_accel/scripts/build_and_run.sh (logs in ai_accel/evidence/).
   Unit tests: bash ai_accel/scripts/run_unit_tests.sh
3. Software builds: bash software/build_demos.sh
   Host tests: bash software/build_host_test.sh
   RTOS scheduler: bash software/build_rtos.sh
4. RV32 C32 core build: bash soc/scripts/build_c32_rv32.sh (local Verilator binary obj_dir/VmkTbSoc_rv32).
5. ACT RV32 configuration: compliance/act-rv32/README.md; report compliance/act-rv32/REPORT.md.
6. SoC smoke: bash soc/scripts/smoke_soc.sh
Note: NEX-RV1 VEGA ET1031 swap-in awaits C-DAC RTL; CAN-FD / AES / ECC / BCH are not implemented in v3.0.0.
