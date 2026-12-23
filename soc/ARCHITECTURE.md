# Bharat Edge-AI SoC -- Architecture

Status: v3.0.0 reference architecture. Design targets are marked; verified evidence is cited.
Reference core: Shakti C32IMACSU (RV32) -- build script and sample verification evidence are in the repository.
VEGA target: C-DAC VEGA ET1031 (RV32IMAC) -- swap-in when released.
Evidence: soc/phase0_evidence/.

## 1. Core selection

### 1.1 Reference core
soc/phase0_evidence/01_vega.txt shows no C-DAC VEGA/ET1031 RTL in repo
(no vendor/, no hardware/). Pivot B applies.

Shakti configs exist in test_soc/c64_c32/:
- c32imacsu_deps.yaml: RV32 I+M+A+C+S+U (primary candidate)
- c32iamfc_deps.yaml:  RV32 I+A+M+F+C (fallback)
- c64_deps.yaml:       RV64GC (final fallback, v2.2.0 baseline)

C32IMACSU matches VEGA XLEN (32-bit); I+M+A+C is a superset of VEGA RV32IMAC.
C32IMACSU was built and simulated in this project. Build recipe: soc/scripts/build_c32_rv32.sh. ACT config and sample trace comparison are under compliance/act-rv32/ (361/362 ELFs generated; sample S-mode trap mismatches documented; full ACT pass is not claimed).

### 1.2 VEGA ET1031 target
Brief section 2.1: 100 MHz, 256 KB SRAM, RV32IMAC, ASTRA peripherals.
RTL not in repo; core is behind a wrapper module for swap-in.

## 2. System block diagram

    +--------------------------------------------------+
    |            Bharat Edge-AI SoC (proposed)         |
    |                                                  |
JTAG+--+  +--------------+     +-----------------------+--+
    |  | C32IMACSU    |     | 4-entry PMP           |  |
    |  | (RV32) core  |<--->| 16B granularity       |  |
    |  +------+-------+     +-----------------------+  |
    |         | AXI4 master                            |
    |         v                                        |
    |  +-------------------------------------------+   |
    |  |        AXI4 interconnect                  |   |
    |  +--+-------+-------+-------+-------+--------+   |
    |     |       |       |       |       |            |
    |  +--v--+ +--v--+ +--v--+ +--v--+ +--v---------+  |
    |  |Boot | |SRAM | |CLINT| |PLIC | |Zone B     |  |
    |  |ROM  | |256KB| |     | |     | |+AI accel  |  |
    |  +-----+ +-----+ +-----+ +-----+ +-----+------+  |
    |  +------------------------------------v-------+  |
    |  | APB / Wishbone peripheral bridge          |  |
    |  +--+--+--+--+--+--+--+--+--+--+--+-----------+  |
    |   UARTx3 SPIx2 I2Cx2 GPIOx32 Timerx3 PWMx8       |
    |   CAN-FD (Phase 2 add-on; absent in repo)        |
    +--------------------------------------------------+

Fabric: AXI4 memory/high-throughput; APB/Wishbone peripherals.

## 3. Memory map (reference; not all blocks RTL-verified)

| Base        | End         | Size  | Region              | Access        |
|-------------|-------------|-------|---------------------|---------------|
| 0x00000000  | 0x00000FFF  | 4 KB  | Debug               | debug only    |
| 0x00001000  | 0x00001FFF  | 4 KB  | Boot ROM            | RO, exec      |
| 0x00010000  | 0x0001FFFF  | 64 KB | Peripherals (APB)   | RW            |
| 0x00020000  | 0x00020FFF  | 4 KB  | RO-PUF (Zone B)     | RW, PMP-lock  |
| 0x00030000  | 0x00030FFF  | 4 KB  | AES-GCM (deferred)  | deferred      |
| 0x00040000  | 0x00040FFF  | 4 KB  | ECC-P256 (deferred) | deferred      |
| 0x00050000  | 0x00050FFF  | 4 KB  | BCH (deferred)      | deferred      |
| 0x00060000  | 0x00060FFF  | 4 KB  | Secure-boot ctrl    | RO after lock |
| 0x00070000  | 0x00070FFF  | 4 KB  | PMP lockdown CSRs   | RW once       |
| 0x00100000  | 0x0010FFFF  | 64 KB | AI accel CSR        | RW            |
| 0x00200000  | 0x0020FFFF  | 64 KB | CAN-FD (Phase 2)    | RW            |
| 0x02000000  | 0x0200FFFF  | 64 KB | CLINT               | RW            |
| 0x0C000000  | 0x0CFFFFFF  | 16 MB | PLIC                | RW            |
| 0x80000000  | 0x8003FFFF  | 256 KB| SRAM                | RW, exec      |

AI accelerator has no dedicated SRAM; weights/activations use main SRAM via
AXI4 master (address in WEIGHT_BASE/INPUT_BASE/OUTPUT_BASE CSRs).

### 3.1 Zone B CSR maps (reference)

RO-PUF @ 0x00020000:
| Offset | Reg   | R/W | Purpose                         |
|--------|-------|-----|---------------------------------|
| 0x00   | CTRL  | RW  | [0] START, [1] SOFT_RST         |
| 0x04   | STATUS| RO  | [0] BUSY, [1] READY, [2] ERROR  |
| 0x10   | KEY0  | RO  | device key word 0 (after READY) |
| 0x14   | KEY1  | RO  | device key word 1               |
| 0x18   | KEY2  | RO  | device key word 2               |
| 0x1C   | KEY3  | RO  | device key word 3               |

Secure boot @ 0x00060000:
| Offset | Reg       | R/W | Purpose                       |
|--------|-----------|-----|-------------------------------|
| 0x00   | SB_CTRL   | RW  | [0] START_VERIFY              |
| 0x04   | SB_STATUS | RO  | [0] BUSY, [1] PASS, [2] FAIL  |
| 0x08   | SB_ADDR   | RW  | image header SRAM address     |
| 0x0C   | SB_LEN    | RW  | image length (bytes)          |

PMP lockdown @ 0x00070000:
| Offset | Reg      | R/W      | Purpose                     |
|--------|----------|----------|-----------------------------|
| 0x00   | PMP_LOCK | RW once  | bit 0 locks PMP entries     |
| 0x04   | PMP_STAT | RO       | bit 0 locked                |

## 4. Edge-AI accelerator specification (implemented for Q15 MLP; see ai_accel/README.md)

| Parameter   | Value                                | Notes              |
|-------------|--------------------------------------|--------------------|
| MAC array   | 64 MACs baseline; 128 option         | brief section 2.2  |
| Frequency   | 100 MHz target                       | brief section 2.2  |
| Throughput  | 6.4 GOPS (64) / 12.8 GOPS (128)      | 2 ops/MAC          |
| Data type   | Q15 fixed-point                      | brief section 2.2  |
| Accumulator | 40-bit signed                        | headroom           |
| Activation  | ReLU hardwired; sigmoid/tanh LUT     | 256-entry LUT      |
| Layers      | Conv1D/2D (<=3x3), depthwise, FC, pooling | MVP scope     |

Interfaces: AXI4-Lite slave (CSR @0x00100000), AXI4 master (DMA to SRAM),
one interrupt line to PLIC. Measured simulation result: 72 MACs in 94 cycles (ai_accel/evidence/ai_accel_sim.log). Peak GOPS is calculated; TOPS/W is a pre-silicon estimate (ai_accel/README.md). No silicon power claim is made.

### 4.1 AI accelerator CSR map

| Offset | Reg         | R/W | Fields                               |
|--------|-------------|-----|--------------------------------------|
| 0x00   | CTRL        | RW  | [0] START, [1] SOFT_RST, [2] IRQ_EN  |
| 0x04   | STATUS      | RO  | [0] BUSY, [1] DONE, [2] ERROR        |
| 0x08   | CFG_MODE    | RW  | [2:0] dtype, [6:4] stride, [9:7] kh  |
| 0x0C   | CFG_LAYERS  | RW  | [7:0] num_layers                     |
| 0x10   | WEIGHT_BASE | RW  | SRAM base address                    |
| 0x14   | INPUT_BASE  | RW  | SRAM base address                    |
| 0x18   | OUTPUT_BASE | RW  | SRAM base address                    |
| 0x1C   | WEIGHT_LEN  | RW  | bytes                                |
| 0x20   | INPUT_LEN   | RW  | bytes                                |
| 0x24   | OUTPUT_LEN  | RW  | bytes                                |
| 0x28   | MAC_COUNT   | RO  | cycles last job                      |
| 0x2C   | CYCLE_COUNT | RO  | total cycles last job                |
| 0x30   | PERF_GOPS   | RO  | GOPS x100 (integer)                  |

## 5. Security architecture (Pivot C: RO-PUF first)

- RO-PUF minimal HW at 0x00020000; 128-bit device key.
- Device key derivation: H(puf_raw || nonce); SHA-256 in software initially.
- Secure boot controller at 0x00060000 verifies image before jump.
- PMP lockdown CSR at 0x00070000; write-once lock.

Proposed PMP table (4 entries, verified pattern from security/pmp_demo/):
| Entry | Region                  | Permissions  | Purpose        |
|-------|-------------------------|--------------|----------------|
| 0     | 0x00001000-0x00001FFF   | R+X          | Boot ROM       |
| 1     | 0x00020000-0x00020FFF   | R+W (M only) | RO-PUF locked  |
| 2     | 0x80000000-0x8003FFFF   | R+W+X        | SRAM           |
| 3     | 0x00010000-0x0001FFFF   | R+W          | Peripherals    |

Deferred per Pivot C: AES-GCM, ECC-P256, BCH (no RTL in repo).
Threat model MVP: U-mode software attacker, flash tamper, rollback check TBD;
out of scope MVP: side-channel, fault injection, silicon probing.

## 6. Core wrapper -- swap boundary (Pivot B)

soc/rtl/core_wrapper.sv exposes: AXI4 master, CLINT/PLIC, JTAG, reset/clock,
IRQ. Implementations: shakti_c32_wrapper.sv (current candidate) and
vega_et1031_wrapper.sv (stub until C-DAC RTL available). Both same ports.

## 7. Clock, reset, boot

- Clock 100 MHz target; free-running sim clock (Verilator --timing).
- Reset active-low async assert/sync deassert.
- Boot: reset vector 0x00001000 -> init CLINT/PLIC/UART0 -> read image from
  flash/SD strap -> secure boot verify -> jump to SRAM entry (0x80000000).

## 8. Verification approach

1. Unit tests per peripheral/block (Verilator).
2. System boot->app test with captured log.
3. Formal on core if RVFI exposed.
4. ACT RV32IMAC config (derive from compliance/act/nexrv1-rv64gc.yaml).
5. Spike --isa=rv32imac differential using scripts/compare_spike.py.

## 9. Out of scope for MVP

No MMU/cache hierarchy; no AES/ECC/BCH RTL; no CAN-FD initially; no DSP/FPU
beyond core; no unverified performance or compliance claims.
