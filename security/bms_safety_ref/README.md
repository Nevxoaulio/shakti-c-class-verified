# BMS Safety Reference Architecture (NEX-RV1 / AIS-156)

## Scope
- Safety state machine on RV32IMAC with PMP-enforced task isolation
- Fault-injection demo: PMP boundary violation -> mcause=0x7, safe-state transition
- Memory budget: SOC estimator firmware fits in 256KB SRAM (VEGA ET1031 class)

## References
- shaheenshafi/safety_riscv_soc (Ibex safety SoC pattern)
- IEEE 11398273: quantized NN SOC estimation on VexRiscv, 126 KiB footprint
