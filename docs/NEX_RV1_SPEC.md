# NEX-RV1 -- SoC Specification (v3.0.0 reference)

Status: v3.0.0 reference platform. No engagement or certification claims.
Reference core: Shakti C32IMACSU (RV32), built and simulated in this project.
Production target: C-DAC VEGA ET1031 (RV32IMAC) swap-in when RTL is available.

## 1. Target markets (from brief section 2.3; not confirmed engagements)

- Smart Energy Metering (target IS 16444 / IS 15959 Class 0.2S; to be tested)
- EV Battery Management (target AIS-156; AEC-Q100 Grade 1; to be tested)
- Industrial Motor Drives (target grid/predictive maintenance)

Outreach directory note: master_company_outreach_directory.csv, if used, is an outreach/prospect list only. No engagement, reply, receipt, partnership, or endorsement is claimed. Confirm with the owner before naming any company externally.

## 2. Top-level spec (reference)

| Parameter       | Reference (C32)           | Production target (VEGA)   |
|-----------------|---------------------------|----------------------------|
| Core            | Shakti C32IMACSU          | C-DAC VEGA ET1031          |
| ISA             | RV32IMACSU                | RV32IMAC                   |
| Frequency       | 100 MHz target            | 100 MHz target             |
| SRAM            | 256 KB                    | 256 KB                     |
| Boot ROM        | 4 KB at 0x1000            | 4 KB at 0x1000             |
| PMP             | 4 entries at 16 B         | 4 entries at 16 B          |
| AI accelerator  | 64 MACs Q15 target        | 64 MACs Q15 target         |
| Zone B security | RO-PUF minimal HW target  | RO-PUF + AES/ECC/BCH target|
| Peripherals     | UARTx3 SPIx2 I2Cx2 GPIOx32 Timerx3 PWMx8 CAN-FD | ASTRA set target |
| Debug           | JTAG DTM target           | JTAG DTM target            |

Full map/spec: soc/ARCHITECTURE.md. Performance, power, compliance, and certification numbers require captured logs before publication.

## 3. Deliverables in v3.0.0

1. Reference BOM and PCB layout: hardware/BOM.csv, hardware/PCB_LAYOUT.md (reference design; not fabricated).
2. Software SDK and BSP: software/ (build and host tests verified; see software/README.md).
3. Three application notes: docs/app_notes/*.pdf.
4. Benchmark report: docs/BHARAT_EDGE_AI_SOC_BENCHMARK.md.
5. Verification report: docs/BHARAT_EDGE_AI_SOC_VERIFICATION.md (full RV32 ACT pass not claimed).
6. Getting-started guide: docs/BHARAT_EDGE_AI_SOC_GETTING_STARTED.md.
7. Datasheet: docs/BHARAT_EDGE_AI_SOC_DATASHEET.md.

Licence: v3.0.0 additions Apache-2.0 (LICENSE); upstream Shakti C-Class BSD-3-Clause (LICENSE.iitm).

## 4. Milestones

v3.0.0 reference platform released. Remaining work: full RV32 ACT pass (S-mode trap semantics), formal verification when RVFI is exposed, VEGA ET1031 swap-in, and CAN-FD / AES-GCM / ECC-P256 / BCH implementation.
