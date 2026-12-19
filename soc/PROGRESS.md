# PROGRESS — Bharat Edge-AI SoC (v3.0.0)

Tick an item only when its evidence exists in the repo or a captured log (rule §10.1).
- Report: `python3 soc/scripts/progress_report.py`
- Tick:   `python3 soc/scripts/tick.py P1.1`
- Untick: `python3 soc/scripts/tick.py --untick P1.1`

## Phase 0 — Feasibility gate (W1)
- [ ] P0.1  inventory script executed; soc/phase0_evidence/ has 00–07 files
- [ ] P0.2  soc/PHASE0_INVENTORY.md table filled, every row cites a path/output
- [ ] P0.3  soc/PHASE0_DECISION.md written: proceed / pivot / stop + rationale
- [ ] P0.4  VEGA ET1031 RTL status confirmed (in hand or not) with evidence line
- [ ] P0.5  Zone B IP status confirmed (RO-PUF / AES / ECC / BCH reality)

## Phase 1 — Architecture (W2–3)
- [ ] P1.1  soc/ARCHITECTURE.md — system block diagram
- [ ] P1.2  soc/ARCHITECTURE.md — chip-level memory map
- [ ] P1.3  soc/ARCHITECTURE.md — Zone B CSR / register map
- [ ] P1.4  soc/ARCHITECTURE.md — AI accelerator spec (MACs, Q15, interfaces)
- [ ] P1.5  soc/ARCHITECTURE.md — security architecture (RO-PUF key, PMP, secure boot)
- [ ] P1.6  architecture reviewed; commit on edge-ai-soc

## Phase 2 — SoC integration (W3–6)
- [ ] P2.1  core instantiated (VEGA or C-Class fallback) in soc/rtl/
- [ ] P2.2  bus fabric integrated (AXI4 / APB / Wishbone)
- [ ] P2.3  memory subsystem: SRAM + boot ROM + flash interface
- [ ] P2.4  clock / reset tree
- [ ] P2.5  Verilator --timing testbench (tb_top.v, +rtldump, +tohost_addr)
- [ ] P2.6  smoke test captured log (LED-blink or UART-echo)
- [ ] P2.7  soc/README.md build + run instructions

## Phase 3 — Edge-AI accelerator (W4–10)
- [ ] P3.1  ai_accel RTL — MAC array + accumulator
- [ ] P3.2  ai_accel RTL — activation LUT (ReLU, sigmoid)
- [ ] P3.3  weight loader (SPI flash or local SRAM)
- [ ] P3.4  software/ai_accel/ai_accel.c driver
- [ ] P3.5  quantised model runs in sim (CNN kws OR MLP vibration)
- [ ] P3.6  benchmark: MACs/cycle, GOPS @ 100 MHz, TOPS/W estimate
- [ ] P3.7  ai_accel/README.md committed

## Phase 4 — Verification (W6–12, parallel)
- [ ] P4.1  unit tests per peripheral (Verilator), logs captured
- [ ] P4.2  system-level boot→app test, log captured
- [ ] P4.3  formal (riscv-formal) on core IF RVFI exposed — result logged
- [ ] P4.4  ACT RV32IMAC config built + run + report
- [ ] P4.5  Spike differential (rv32) run + report
- [ ] P4.6  soc/VERIFICATION.md with pass/fail numbers
- [ ] P4.7  no regression of v2.2.0 numbers (datasheet still readable)

## Phase 5 — Software stack (W8–14)
- [ ] P5.1  bootloader + memory map BSP
- [ ] P5.2  bare-metal drivers for each peripheral
- [ ] P5.3  RTOS integration (FreeRTOS or Zephyr) builds + boots
- [ ] P5.4  demo: smart meter (ADC → metrology → UART, PMP-isolated key)
- [ ] P5.5  demo: EV BMS (CAN-FD → SoH inference → PWM)
- [ ] P5.6  demo: industrial (PWM control + vibration anomaly on AI accel)
- [ ] P5.7  software/README.md quick-start

## Phase 6 — Public release (W14–18)
- [ ] P6.1  app note 1 — smart metering (PDF)
- [ ] P6.2  app note 2 — EV BMS (PDF)
- [ ] P6.3  app note 3 — industrial drive (PDF)
- [ ] P6.4  reference BOM + PCB layout (≤ ₹15,000 target), public
- [ ] P6.5  docs/BHARAT_EDGE_AI_SOC_DATASHEET.md
- [ ] P6.6  docs/BHARAT_EDGE_AI_SOC_VERIFICATION.md
- [ ] P6.7  docs/BHARAT_EDGE_AI_SOC_BENCHMARK.md
- [ ] P6.8  docs/BHARAT_EDGE_AI_SOC_GETTING_STARTED.md (30-min demo)
- [ ] P6.9  tag v3.0.0 on main after CI green
- [ ] P6.10 public GitHub release + announcement posts (HN / r/RISCV / LinkedIn)
