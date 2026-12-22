# PHASE 0 — Decision

**Decision: PROCEED — Pivot B (C-Class fallback core) + Pivot C (RO-PUF-first security).**
**Date:** 2026-12-20
**Evidence:** soc/PHASE0_INVENTORY.md, soc/phase0_evidence/00–07

## Gate conditions applied (Section 6.3 of the brief)

| Condition (Section 6.3) | Observed | Evidence |
|---|---|---|
| Core + peripherals + basic EDA access present → proceed | Peripherals ✅, EDA open tools ✅, VEGA core ❌ | inventory rows 1–10, 30 |
| Core present, EDA pending → open tools | N/A (core absent) | — |
| Core NOT released by C-DAC → Pivot B | **TRUE** | inventory rows 1–2 |
| Zone B not implemented → Pivot C | **TRUE** | inventory rows 13–17 |
| Pivot A (open tools: Yosys/Verilator/OpenLane 2) | **TRUE** — toolchain complete locally | inventory row 30 |

## Rationale

1. **VEGA ET1031 RTL is not in hand.** No `vendor/`, no `hardware/`; `find` for
   `*vega*`/`*et1031*` returns only doc skeletons under `security/vega_ecosystem/`.
   No ChipIN/EDA/PDK artefacts in the repo. Per Section 6.3 this is the Pivot B trigger.

2. **Zone B is not implemented.** RO-PUF is a 423-byte README; AES-GCM, ECC-P256
   (crypto — `devices/ecc/` is error-correcting code), and BCH have zero hits.
   Per Section 6.3 this is the Pivot C trigger: RO-PUF first (minimal HW + software),
   defer AES/ECC/BCH to Phase 5 or source open cores.

3. **Peripherals are substitutable.** ASTRA is C-DAC's naming; the verified Shakti
   `devices/` library provides functionally-equivalent UART/SPI/I²C/GPIO/PWM/
   timer/CLINT/PLIC. Mapping documented in ARCHITECTURE.md. One real gap: CAN-FD.

4. **The harness transfers.** ACT4 config (`compliance/act/nexrv1-rv64gc.yaml`,
   already NEX-RV1-named), CoreMark port (2.30), PMP demo, Spike diff script,
   Verilator `--timing` TB all reusable. Only `~/vtb/obj/Vtb_top` needs rebuilding.

5. **Open tools satisfy the design flow.** gcc, verilator, iverilog, yosys, sby,
   bsc, spike, sail, act all present (row 30). No commercial PDK needed for the
   reference design; PDK stays out of the repo per Section 8.

## Consequences

- **v3.0.0 reference platform ships on the verified C-Class core (RV64GC).**
  Wording in the datasheet must be honest: the platform is core-agnostic and is
  demonstrated on the verified core; NEX-RV1 is the VEGA ET1031 (RV32IMAC) variant.
- **Core-swap boundary:** the SoC architecture keeps the core behind an abstract
  bus/CSR wrapper so swapping C-Class → VEGA is a wrapper change, not a redesign.
- **ACT reporting:** the C-Class run is RV64GC (443/624, already have). Build the
  RV32IMAC ACT config now (Phase 4) so it is ready the day VEGA lands. Report both.
- **Security:** RO-PUF minimal HW + software in Phase 3/5; AES-GCM / ECC-P256 / BCH
  deferred, sourced from open cores if needed.
- **CAN-FD:** Phase 2 add-on (no device in tree).
- **Linux path:** `linux/` belongs to another chat — do not touch; coordinate.

## Risks

| Risk | Mitigation |
|---|---|
| VEGA never delivered | Pivot B deliverable is complete on its own; VEGA is an upgrade path |
| RV32IMAC target vs RV64GC reference mismatch | Core-agnostic architecture; both ACT configs reported |
| Zone B scope creep | RO-PUF only; defer the rest |
| CAN-FD adds schedule | Phase 2, time-boxed; open core fallback |
| `test_soc/c64_c32/` may contain an RV32 core | Inspect in Phase 1 — could reduce mismatch |

## Gate closed

`soc/PHASE0_INVENTORY.md` + `soc/PHASE0_DECISION.md` written; "proceed with pivot"
recorded and justified. Phase 1 may begin.

---

## Addendum (Phase 1 entry, 2026-12-20) -- Reference core changed

Phase 0 concluded with "Pivot B: build on verified C-Class (RV64GC)". The Phase 1
entry inspection of test_soc/c64_c32/ found RV32 configs already present:

- c32imacsu_deps.yaml -- RV32 I+M+A+C+S+U (SELECTED as reference core)
- c32iamfc_deps.yaml  -- RV32 I+A+M+F+C (fallback if C32IMACSU does not build)
- c64_deps.yaml       -- RV64GC (final fallback, known-green at v2.2.0)

Revised: reference core = C32IMACSU (RV32). Rationale in soc/ARCHITECTURE.md
section 1.1. Effect: ACT4, differential, CoreMark all run RV32, which matches
VEGA's XLEN. The VEGA swap remains a core-wrapper change.

No other Phase 0 decision changes.
