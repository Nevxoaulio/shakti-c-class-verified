#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p software/build software/evidence
gcc -O2 -Isoftware/rtos software/host_test/test_rtos.c software/rtos/mini_rtos.c -o software/build/test_rtos 2>&1 | tee software/evidence/rtos_host_build.log
./software/build/test_rtos 2>&1 | tee software/evidence/rtos_host.log
CC=riscv64-unknown-elf-gcc
CFLAGS="-march=rv32imac -mabi=ilp32 -O2 -nostdlib -ffreestanding -Isoftware/drivers -Isoftware/rtos"
$CC $CFLAGS -T software/bsp/link.ld software/bsp/start.S software/drivers/uart.c software/rtos/mini_rtos.c software/demos/rtos_demo_main.c -o software/build/rtos_demo.elf 2>&1 | tee -a software/evidence/rtos_host_build.log
riscv64-unknown-elf-size software/build/rtos_demo.elf 2>&1 | tee -a software/evidence/rtos_host_build.log
echo RTOS_BUILD_DONE | tee -a software/evidence/rtos_host_build.log
