# Reference Eval Board -- Layout (v0.1 reference)

## Board
- 100 mm x 80 mm, 4-layer (signal / GND / PWR / signal)
- Power: 5 V in via USB -> 3.3 V LDO + 1.8 V LDO
- Clock: 100 MHz crystal adjacent to SoC, 5 mm trace max

## Stackup
| Layer | Purpose |
|---|---|
| L1 | Component side + high-speed routing |
| L2 | GND plane (solid) |
| L3 | 3.3 V / 1.8 V split plane |
| L4 | Bottom routing + low-speed |

## Placement (component side)
- SoC center-left, JTAG header top-left
- Crystal directly beneath SoC clock pin (5 mm rule)
- SPI flash below SoC, < 20 mm trace
- microSD right edge, aligned with edge
- UART-USB to the right, isolated from clock
- Power LDOs top-right, away from digital clock
- GPIO / SPI / I2C / PWM expansion headers along bottom + right edge
- Mounting holes at 4 corners, 5 mm inset

## Routing rules
- 50 ohm single-ended for clock and JTAG TCK/TMS
- Length match within 5 mm for JTAG TMS/TCK pair
- GND via under each decoupling cap
- Continuous return path on L2
- SPI flash, SD card: 30 ohm series resistors near source

## Schematic blocks
1. SoC + decoupling array
2. 100 MHz crystal oscillator
3. Reset button + RC
4. Boot mode switch (flash vs SD)
5. JTAG 20-pin header
6. SPI flash (16 MB)
7. microSD slot
8. UART-USB bridge
9. Power: USB 5 V -> LDO 3.3 V -> LDO 1.8 V
10. Expansion headers: 2x UART, 1x SPI, 1x I2C, 4x PWM, 8x GPIO
11. Test points: clk, rst, tohost, GND, 3V3

## Bill of materials
See hardware/BOM.csv (part references only; vendor pricing quoted on request).
