# Bharat Edge-AI SoC v3.0.0 -- Release Notes

Status: released; tag v3.0.0; CI green.

## Summary
Bharat Edge-AI SoC reference platform: architecture, RTL wrappers, edge-AI accelerator, software BSP and demos, verification evidence, documentation, and reference eval-board BOM/layout.

## Deliverables in this release
- soc/ARCHITECTURE.md -- memory map, Zone B CSR maps, AI-accelerator spec, security architecture.
- soc/rtl/ -- core wrapper and swap boundary.
- ai_accel/ -- Q15 8-8-1 MLP accelerator RTL, testbench, model generators, driver, benchmark.
- software/ -- BSP, seven drivers, demo logic, host tests, mini RTOS scheduler.
- docs/BHARAT_EDGE_AI_SOC_*.md -- datasheet, verification, benchmark, getting-started.
- docs/app_notes/ -- three application-note PDFs (smart meter, EV BMS, industrial).
- hardware/BOM.csv and hardware/PCB_LAYOUT.md -- reference eval board (part references only).
- compliance/act-rv32/ -- RV32IMAC ACT config and verification report.
- LICENSE -- Apache-2.0 for v3.0.0 additions; upstream Shakti C-Class remains BSD-3-Clause (LICENSE.iitm).

## Verification evidence in this release
- C32 RV32IMAC build: soc/scripts/build_c32_rv32.sh; build log soc/evidence/c32_build6.log.
- AI accelerator RTL: PASS (ai_accel/evidence/ai_accel_sim.log); unit tests PASS.
- ACT RV32IMAC: config valid; 361/362 ELFs generated; sample RV32I trace comparison documented in compliance/act-rv32/evidence/act_sample_compare_i.log (159 S-mode trap mismatches); full-suite pass is not claimed.
- Minimal RV32 tohost differential test: PASS during Phase 4 (soc/PROGRESS.md; compliance/act-rv32/REPORT.md).
- Software RV32 demo builds: BUILD_DONE; host logic tests: HOST_TEST_PASS; mini RTOS scheduler: RTOS_TEST=PASS.
- C-Class RV64GC baseline: 443/624 ACT PASS (v2.2.0; docs/C_CLASS_DATASHEET.md).

## Known limitations
- Full RV32IMAC ACT suite not passed; S-mode trap semantics differ.
- Formal (riscv-formal) not run because the current core does not expose RVFI.
- TOPS/W is a pre-silicon estimate only.
- CAN-FD RTL not in the repo; AES-GCM / ECC-P256 / BCH deferred.
- Peripheral-level unit tests and a full system boot-to-app test are not claimed beyond the captured logs.
- VEGA ET1031 swap-in awaits C-DAC RTL.

## Licence
v3.0.0 additions are under Apache-2.0 (LICENSE). Upstream Shakti C-Class sources are under BSD-3-Clause (LICENSE.iitm).
