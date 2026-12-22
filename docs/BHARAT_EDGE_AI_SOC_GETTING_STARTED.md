# Bharat Edge-AI SoC -- Getting Started (draft)

1. Inspect architecture: soc/ARCHITECTURE.md
2. Build/run AI accelerator test:
   bash ai_accel/scripts/build_and_run.sh
   Logs: ai_accel/evidence/
3. Build software demos:
   bash software/build_demos.sh
4. Host logic test:
   bash software/build_host_test.sh
5. SoC smoke (fallback): bash soc/scripts/smoke_soc.sh
Note: full RV32 SoC simulation and NEX-RV1 VEGA swap-in pending.
