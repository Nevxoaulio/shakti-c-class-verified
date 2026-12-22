# NEX-RV1 -- SoC Specification (v0.1 draft)

Status: draft; Phase 1. No unverified engagement/compliance claims.
Reference core candidate: Shakti C32IMACSU (RV32) pending Phase 2 build check.
Production target: C-DAC VEGA ET1031 (RV32IMAC) after release.

## 1. Target markets (from brief section 2.3; not confirmed engagements)

- Smart Energy Metering (target IS 16444 / IS 15959 Class 0.2S; to be tested)
- EV Battery Management (target AIS-156; AEC-Q100 G1; to be tested)
- Industrial Motor Drives (target grid/predictive maintenance)

Outreach directory note: master_company_outreach_directory.csv, if used, is an
outreach/prospect list only. No engagement, reply, receipt, partnership or
endorsement is claimed. Confirm with the user before naming any company
externally.

## 2. Proposed top-level spec (draft)

| Parameter       | Reference candidate (C32) | Production target (VEGA) |
|-----------------|---------------------------|--------------------------|
| Core            | Shakti C32IMACSU          | C-DAC VEGA ET1031        |
| ISA             | RV32IMACSU                | RV32IMAC                 |
| Frequency       | 100 MHz target            | 100 MHz target           |
| SRAM            | 256 KB                    | 256 KB                   |
| Boot ROM        | 4 KB @ 0x1000             | 4 KB @ 0x1000            |
| PMP             | 4 entries @ 16 B          | 4 entries @ 16 B         |
| AI accelerator  | 64 MACs Q15 target        | 64 MACs Q15 target       |
| Zone B security | RO-PUF minimal HW target  | RO-PUF+AES/ECC/BCH target|
| Peripherals     | UARTx3 SPIx2 I2Cx2 GPIOx32 Timerx3 PWMx8 CAN-FD | ASTRA set target |
| Debug           | JTAG DTM target           | JTAG DTM target          |

Full map/spec: soc/ARCHITECTURE.md. All performance, power, compliance and
certification numbers require captured logs before publication.

## 3. Deliverables (per brief section 3.2; planned)

1. Reference BOM + PCB layout (draft; not built)
2. Software SDK + BSP (planned)
3. Three application notes (planned)
4. Benchmark report (planned; numbers only after logs)
5. Compliance report (planned; ACT RV32IMAC etc. after runs)
6. Getting-started guide (planned)
7. Datasheet (planned)
Licence: TBD by user (brief lists Apache 2.0 or Solderpad; confirm before release).

## 4. Milestones (planned; tags only after evidence)
Phase 0 gate closed; Phase 1 architecture draft; Phase 2 integration pending;
Phase 3 AI accel pending; Phase 4 verification pending; Phase 5 software pending;
Phase 6 public release pending. Do not claim any tag/run until evidence exists.
