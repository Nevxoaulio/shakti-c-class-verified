# Bharat Edge-AI SoC -- Verification (v3.0.0)

Status: v3.0.0 release verification summary. Only captured evidence is cited.

## Captured evidence
- C-Class RV64GC baseline (v2.2.0): 443/624 ACT PASS (docs/C_CLASS_DATASHEET.md).
- C32 RV32IMAC build: soc/scripts/build_c32_rv32.sh; log soc/evidence/c32_build6.log.
- AI accelerator RTL simulation: ai_accel/evidence/ai_accel_sim.log -- AI_ACCEL_TEST=PASS (OUT_GOT=5d60 EXP=5d60; 94 cycles for 72 MACs).
- AI accelerator unit tests: ai_accel/evidence/mac_unit_sim.log and lut_unit_sim.log -- PASS.
- ACT RV32IMAC: config valid; 361/362 ELFs generated; Exceptions_S-00 blocked by Sail 0.17.1 assertion; sample RV32I trace comparison in compliance/act-rv32/evidence/act_sample_compare_i.log shows 159 S-mode trap mismatches; full-suite pass is not claimed.
- Minimal RV32 tohost differential test: PASS during Phase 4 (see soc/PROGRESS.md; compliance/act-rv32/REPORT.md).
- Software: software/evidence/build.log BUILD_DONE; software/evidence/host_demo.log HOST_TEST_PASS; software/evidence/rtos_host.log RTOS_TEST=PASS.
- Regression check: soc/evidence/regression_check.log.

## Known limitations
- Full RV32IMAC ACT suite not passed; S-mode trap semantics differ (compliance/act-rv32/REPORT.md).
- Formal (riscv-formal) not run: current core does not expose RVFI (P4.3 is N/A).
- TOPS/W is a pre-silicon estimate only.
- CAN-FD RTL absent; AES-GCM / ECC-P256 / BCH deferred per Pivot C.
- Peripheral-level unit tests and a full system boot-to-app test are not claimed beyond the captured logs.
