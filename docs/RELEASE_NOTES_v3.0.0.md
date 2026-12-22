# Bharat Edge-AI SoC v3.0.0 -- Release Notes (draft)

## Summary
Reference platform: architecture, SoC integration, edge-AI accelerator,
verification baseline, software BSP, and public docs.

## Deliverables in this release
- soc/ARCHITECTURE.md -- memory map, Zone B CSRs, AI-accel spec, security
- soc/rtl/ -- core wrapper boundary (C-Class RV64GC fallback)
- ai_accel/ -- Q15 8-8-1 MLP accelerator RTL, TB, driver, benchmark
- software/ -- BSP, drivers, demo logic, mini RTOS scheduler, host tests
- docs/BHARAT_EDGE_AI_SOC_*.md -- datasheet, verification, benchmark, getting-started
- docs/app_notes/ -- three application notes (smart meter, EV BMS, industrial)
- hardware/BOM.csv + PCB_LAYOUT.md -- reference eval board (draft)
- compliance/act-rv32/ -- RV32IMAC ACT config (run pending RV32 core build)

## Verified in this release
- AI accelerator RTL: PASS (ai_accel/evidence/ai_accel_sim.log)
- Unit tests (mac_array, activation_lut): see evidence
- Software RV32 demo builds: BUILD_DONE with 3 ELF sizes
- Host logic tests: HOST_TEST_PASS
- Mini RTOS scheduler: RTOS_TEST_PASS
- v2.2.0 baseline (C-Class RV64GC): 443/624 ACT PASS
- Regression check: docs/C_CLASS_DATASHEET.md unchanged

## Known limitations
- RV32IMAC ACT / Spike differential run deferred (needs C32 or VEGA core build)
- Formal (riscv-formal) deferred (RVFI not exposed on current core)
- TOPS/W is pre-silicon estimate only
- CAN-FD RTL not in repo (Phase 2 add-on)
- AES-GCM / ECC-P256 / BCH deferred (Pivot C)
- Linux boot in separate workstream (linux/ dir)
- CI tag on main requires merge to main + CI green

## Licence
To be confirmed by owner before public release.
