# Verification status (Phase 4)

## Captured evidence
- v2.2.0 baseline (C-Class RV64GC): 443/624 ACT PASS (docs/C_CLASS_DATASHEET.md)
- AI accelerator RTL sim: ai_accel/evidence/ai_accel_sim.log -- AI_ACCEL_TEST=PASS
- Regression check: soc/evidence/regression_check.log

## Pending (no claim yet)
- ACT RV32IMAC config/run for C32/VEGA target
- Spike rv32 differential against RTL
- formal (riscv-formal) on the target core
- unit tests per peripheral under Verilator
- system boot->app test for the new SoC wrapper

No new pass/fail numbers are claimed beyond the captured logs above.

## RVFI / formal status (P4.3)

Grep for RVFI across the tree returned no matches (evidence:
soc/evidence/phase2_inspection.log -- "formal/rvfi present?" section empty).
The current Shakti C-Class core does not expose RVFI signals, so riscv-formal
cannot run on it as-is. P4.3 is N/A for the current core; formal is scheduled
for the VEGA ET1031 swap-in if RVFI is exposed there.
