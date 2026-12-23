# Software stack

Status: v3.0.0. Evidence logs are in software/evidence/.

## Contents
- software/bsp/start.S, software/bsp/link.ld -- RV32IMAC startup and SRAM linker script.
- software/drivers/{uart,spi,i2c,gpio,timer,pwm,can}.c/.h -- bare-metal drivers.
- software/ai_accel/ai_accel.c/.h -- accelerator CSR driver.
- software/demos/{smart_meter,ev_bms,industrial}/main.c -- demo entry stubs.
- software/demos/common/demo_logic.c/.h -- host-testable metrology / BMS / vibration logic.
- software/rtos/mini_rtos.c/.h -- minimal task scheduler.
- software/host_test/ -- host tests.

## Verified
- RV32 demo builds: bash software/build_demos.sh -- BUILD_DONE (3 ELFs).
- Host logic tests: bash software/build_host_test.sh -- HOST_TEST_PASS.
- Mini RTOS scheduler: bash software/build_rtos.sh -- RTOS_TEST=PASS; rtos_demo.elf built.
- Build logs: software/evidence/build.log, software/evidence/host_demo.log, software/evidence/rtos_host.log.

## Limitations
- Demo runtime on a full SoC requires simulation or board; current demo mains are buildable stubs.
- CAN-FD driver is a stub because CAN-FD RTL is not in the repository.
- RTOS integration in v3.0.0 is the included mini scheduler; FreeRTOS/Zephyr are not integrated.
