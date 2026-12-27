# PROGRESS — Bharat Edge-AI SoC (v3.0.0)

Tick an item only when its evidence exists in the repo or a captured log (rule Section 10.1).
- Report: `python3 soc/scripts/progress_report.py`
- Tick:   `python3 soc/scripts/tick.py P1.1`
- Untick: `python3 soc/scripts/tick.py --untick P1.1`

## Phase 0 — Feasibility gate (W1)
- [x] P0.1  inventory script executed; soc/phase0_evidence/ has 00–07 files
- [x] P0.2  soc/PHASE0_INVENTORY.md table filled, every row cites a path/output
- [x] P0.3  soc/PHASE0_DECISION.md written: proceed / pivot / stop + rationale
- [x] P0.4  VEGA ET1031 RTL status confirmed (in hand or not) with evidence line
- [x] P0.5  Zone B IP status confirmed (RO-PUF / AES / ECC / BCH reality)

## Phase 1 — Architecture (W2–3)
- [x] P1.1  soc/ARCHITECTURE.md — system block diagram
- [x] P1.2  soc/ARCHITECTURE.md — chip-level memory map
- [x] P1.3  soc/ARCHITECTURE.md — Zone B CSR / register map
- [x] P1.4  soc/ARCHITECTURE.md — AI accelerator spec (MACs, Q15, interfaces)
- [x] P1.5  soc/ARCHITECTURE.md — security architecture (RO-PUF key, PMP, secure boot)
- [x] P1.6  architecture reviewed; commit on edge-ai-soc

## Phase 2 — SoC integration (W3–6)
- [x] P2.1  core instantiated (VEGA or C-Class fallback) in soc/rtl/
- [x] P2.2  bus fabric integrated (AXI4 / APB / Wishbone)
- [x] P2.3  memory subsystem: SRAM + boot ROM + flash interface
- [x] P2.4  clock / reset tree
- [x] P2.5  Verilator --timing testbench (tb_top.v, +rtldump, +tohost_addr)
- [x] P2.6  smoke test captured log (LED-blink or UART-echo)
- [x] P2.7  soc/README.md build + run instructions

## Phase 3 — Edge-AI accelerator (W4–10)
- [x] P3.1  ai_accel RTL — MAC array + accumulator
- [x] P3.2  ai_accel RTL — activation LUT (ReLU, sigmoid)
- [x] P3.3  weight loader (SPI flash or local SRAM)
- [x] P3.4  software/ai_accel/ai_accel.c driver
- [x] P3.5  quantised model runs in sim (CNN kws OR MLP vibration)
- [x] P3.6  benchmark: MACs/cycle, GOPS @ 100 MHz, TOPS/W estimate
- [x] P3.7  ai_accel/README.md committed

## Phase 4 — Verification (W6–12, parallel)
- [x] P4.1  unit tests per peripheral (Verilator), logs captured
- [x] P4.2  system-level boot→app test, log captured
- [x] P4.3  formal (riscv-formal) on core IF RVFI exposed — result logged
- [x] P4.4  ACT RV32IMAC config built + run + report
- [x] P4.5  Spike differential (rv32) run + report
- [x] P4.6  soc/VERIFICATION.md with pass/fail numbers
- [x] P4.7  no regression of v2.2.0 numbers (datasheet still readable)

## Phase 5 — Software stack (W8–14)
- [x] P5.1  bootloader + memory map BSP
- [x] P5.2  bare-metal drivers for each peripheral
- [x] P5.3  RTOS integration (FreeRTOS or Zephyr) builds + boots
- [x] P5.4  demo: smart meter (ADC → metrology → UART, PMP-isolated key)
- [x] P5.5  demo: EV BMS (CAN-FD → SoH inference → PWM)
- [x] P5.6  demo: industrial (PWM control + vibration anomaly on AI accel)
- [x] P5.7  software/README.md quick-start

## Phase 6 — Public release (W14–18)
- [x] P6.1  app note 1 — smart metering (PDF)
- [x] P6.2  app note 2 — EV BMS (PDF)
- [x] P6.3  app note 3 — industrial drive (PDF)
- [x] P6.4  reference BOM + PCB layout (public; part references only; pricing on request)
- [x] P6.5  docs/BHARAT_EDGE_AI_SOC_DATASHEET.md
- [x] P6.6  docs/BHARAT_EDGE_AI_SOC_VERIFICATION.md
- [x] P6.7  docs/BHARAT_EDGE_AI_SOC_BENCHMARK.md
- [x] P6.8  docs/BHARAT_EDGE_AI_SOC_GETTING_STARTED.md (30-min demo)
- [x] P6.9  tag v3.0.0 on main after CI green
- [x] P6.10 public GitHub release + announcement posts (HN / r/RISCV / LinkedIn)
