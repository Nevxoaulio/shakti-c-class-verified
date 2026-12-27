# Bharat Edge-AI SoC -- Benchmark (v3.0.0)

Status: v3.0.0. Numbers reference captured logs or stated estimates.
- AI accelerator simulation: 72 MACs in 94 cycles (load-dominated); peak array 64 MACs/cycle; peak at 100 MHz 12.8 GOPS theoretical; measured job 0.153 GOPS.
- TOPS/W: pre-silicon estimate only (see ai_accel/README.md; 28nm 0.9V, 2-5 pJ/MAC assumption; about 0.4-1.0 TOPS/W peak).
- CoreMark baseline (C-Class RV64GC): 2.30 CoreMark/MHz from v2.2.0; evidence bench/coremark/coremark_banner.txt (25 iterations).
- RV32 CoreMark: not measured in this release.
