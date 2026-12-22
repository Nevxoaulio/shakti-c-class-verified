#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
CC=riscv64-unknown-elf-gcc
CFLAGS="-march=rv32imac -mabi=ilp32 -O2 -nostdlib -ffreestanding -Isoftware/drivers -Isoftware/demos/common"
LIBGCC="$($CC -march=rv32imac -mabi=ilp32 -print-libgcc-file-name)"
mkdir -p software/build software/evidence
: > software/evidence/build.log
DRIVERS="software/drivers/uart.c software/drivers/spi.c software/drivers/i2c.c software/drivers/gpio.c software/drivers/timer.c software/drivers/pwm.c software/drivers/can.c"
for d in smart_meter ev_bms industrial; do
  $CC $CFLAGS -T software/bsp/link.ld software/bsp/start.S \
    $DRIVERS software/demos/common/demo_logic.c software/demos/$d/main.c \
    $LIBGCC -o software/build/$d.elf 2>&1 | tee -a software/evidence/build.log
done
$CC $CFLAGS -c software/ai_accel/ai_accel.c -o software/build/ai_accel.o 2>&1 | tee -a software/evidence/build.log
for d in smart_meter ev_bms industrial; do
  riscv64-unknown-elf-size software/build/$d.elf 2>&1 | tee -a software/evidence/build.log
done
echo BUILD_DONE | tee -a software/evidence/build.log
