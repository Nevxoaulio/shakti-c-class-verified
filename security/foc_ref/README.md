# FOC Motor Control Integration Reference (NEX-RV1)

## Target
- 50 kHz control loop, SVPWM, 5 ns PWM resolution (Lattice FOC RD baseline)
- NEX-RV1 as host MCU; FOC accelerator on APB/AXI4
- Deterministic interrupt latency measurement on RV32IMAC

## Open-source baseline
- Lattice FOC Motor Control Reference Design (RISC-V MC + FOC IP)
- Cogless (WCH CH32M007G8R6 brushless ESC, FOC experimental)
