# Edge-AI Accelerator (Q15 MLP) -- Phase 3

## Implementation
- ai_accel/rtl/mac_array.sv -- 8 groups x 8 lanes Q15 MAC array, 40-bit accumulate
- ai_accel/rtl/activation_lut.sv -- 256-entry Q15 sigmoid LUT
- ai_accel/rtl/ai_accel_top.sv -- CSR slave + memory master + FSM (8-8-1 MLP)
- ai_accel/tb/tb_ai_accel.sv -- Verilator testbench
- ai_accel/scripts/{gen_lut.py,gen_model.py,build_and_run.sh}
- software/ai_accel/ai_accel.c/.h -- CSR driver

## Verification evidence (captured)
- Build log: ai_accel/evidence/verilator_build.log (Verilator 5.032)
- Sim log: ai_accel/evidence/ai_accel_sim.log
- Result: OUT_GOT=5d60 EXP=5d60 AI_ACCEL_TEST=PASS
- INFER_CYCLES=94 (includes loading 64 W1 + 8 B1 + 8 IN + 8 W2 + 1 B2 + 1 store)

## Benchmark (measured in simulation)
- Model: 8 inputs -> 8 hidden (ReLU) -> 1 output (sigmoid LUT), Q15
- MAC operations: 64 (layer1) + 8 (layer2) = 72 MACs
- Peak array: 64 MACs/cycle (8x8)
- Job cycles: 94
- Effective: 72/94 = 0.77 MACs/cycle for this load-dominated tiny job
- Peak @100MHz: 64*2*100M = 12.8 GOPS
- Job throughput @100MHz: 72*2/94*100M = 0.153 GOPS
- TOPS/W: pre-silicon estimate only (see below; no PDK power model in repo)

## Status
RTL, model, and unit tests pass in Verilator. Measured simulation job: 72 MACs in 94 cycles.
TOPS/W is an estimate with stated assumptions; it is not silicon-measured and is not a certified compliance number.

## TOPS/W -- pre-silicon estimate (P3.6)

No PDK/synthesis run exists in this repo. The following is an engineering
estimate with explicit assumptions (not silicon-measured).

Assumption: 28nm CMOS, 0.9V, 16-bit MAC energy 2-5 pJ/MAC
(literature range for Q15 MAC without a dedicated SRAM port).

Peak math (64 MACs @ 100 MHz = 6.4 GMAC/s = 12.8 GOPS):
- 2 pJ/MAC -> 64 * 2 * 100MHz = 12.8 mW -> 12.8 GOPS / 12.8 mW = 1.0 TOPS/W
- 5 pJ/MAC -> 32 mW -> 0.4 TOPS/W
- Range: 0.4 - 1.0 TOPS/W peak (midpoint 0.7 TOPS/W)

Measured job: 72 MACs / 94 cycles -> 76.6 MMAC/s = 0.153 GOPS
Lower than peak due to load-dominated state machine (see ai_accel_sim.log).

Actual silicon TOPS/W must be measured after synthesis; not claimed.
