# Software stack (draft)

Status: Phase 5 partial. Build evidence: software/evidence/build.log.
No runtime/simulation execution claimed yet.

## Contents
- software/bsp/start.S, link.ld -- minimal RV32IMAC startup and SRAM linker script
- software/drivers/uart.c/.h -- UART0 minimal driver
- software/ai_accel/ai_accel.c/.h -- AI accelerator CSR driver
- software/demos/{smart_meter,ev_bms,industrial}/main.c -- buildable stubs
- software/build_demos.sh -- builds three ELFs with riscv64-unknown-elf-gcc

## Build
    bash software/build_demos.sh
Outputs: software/build/*.elf; log: software/evidence/build.log

## Not yet done
- peripheral drivers beyond UART
- RTOS integration
- runtime demo execution (requires SoC simulation)
- CAN-FD driver (no device in repo)
