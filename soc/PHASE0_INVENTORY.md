# PHASE 0 — Inventory & Feasibility Gate

**Project:** Bharat Edge-AI SoC Reference Platform
**Branch:** edge-ai-soc (HEAD d7ff837)
**Base:** v2.3.0-pmp-priv112 (59618fe, tag v2.3.0-plan)
**Date:** 2026-12-20
**Evidence dir:** soc/phase0_evidence/ (committed at d7ff837)

Gap severity: BLOCKER / HIGH / MEDIUM / LOW / NONE / EXTERNAL (not in repo).

## A. Feature inventory

| # | Feature | Present? | Evidence (file:line or path) | Gap severity | Decision |
|---|---|---|---|---|---|
| 1 | C-DAC VEGA ET1031 RTL (core source) | **NO** | `find -iname '*vega*' -o -iname '*et1031*'` → only `security/vega_ecosystem/README.md:4` (doc); no `vendor/`, no `hardware/` (01_vega.txt) | BLOCKER (VEGA path) | **Pivot B** — C-Class fallback |
| 2 | VEGA licence / ChipIN access letter | **NO** | 05_dli_chipin.txt: only `stdlib.h` false positives (`*dli*` ⊂ "stdlib"); no PDFs in docs/ | BLOCKER (VEGA path) | Pivot B; track letter outside repo |
| 3 | ASTRA peripheral set (C-DAC naming) | **NO — substitute** | 0 hits for `*astra*` (02_astra.txt). Shakti `devices/` provides equivalents (see rows 4–10) | LOW (substitute) / MEDIUM (naming) | Use Shakti `devices/`; document ASTRA→Shakti map in ARCHITECTURE.md |
| 4 | UART | YES | `devices/uart/uart.bsv`, `devices/uart_v2/uart.bsv`, `devices/uart_v3/uart.bsv` | NONE | reuse |
| 5 | SPI / QSPI | YES | `devices/spi/spi.bsv`, `devices/spi_v2/sspi.bsv`, `devices/qspi/qspi.bsv` | NONE | reuse |
| 6 | I²C | YES | `devices/i2c/i2c.bsv`, `devices/i2c_v2/i2c.bsv` | NONE | reuse |
| 7 | GPIO | YES | `devices/gpio/`, `devices/gpio_v2/`, `devices/gpio_v3/` (each `gpio.bsv`) | NONE | reuse |
| 8 | Timer / CLINT | YES | `devices/clint/clint.bsv`, `devices/gptimer/gptimer.bsv`, `devices/gpt_lite/` | NONE | reuse |
| 9 | PWM | YES | `devices/pwm/pwm.bsv`, `devices/pwm_v2/pwm.bsv` | NONE | reuse |
| 10 | Interrupt controller / PLIC | YES | `devices/plic/`, `devices/riscv-plic/`, `devices/clic/` | NONE | reuse |
| 11 | CAN-FD | **NO** | `devices/` listing (01_vega.txt) has no `can/` dir; find `*can*` → 0 device hits | MEDIUM | Phase 2 add-on / source open core |
| 12 | Boot ROM + boot flash/SD | YES | `devices/bootrom/`, `devices/sdcard/`, `devices/sram` via `devices/bram/`, `devices/tcm/` | NONE | reuse |
| 13 | RO-PUF (hardware RTL) | **NO** | `security/rot_puf_demo/` = `README.md` only (423 B, 03_zone_b.txt) | MEDIUM | **Pivot C** — minimal HW in Phase 3 |
| 14 | RO-PUF (software/firmware only) | **NO** | same | MEDIUM | Phase 5 |
| 15 | AES-GCM (HW or FW) | **NO** | find `*aes*` → 0 hits (03_zone_b.txt) | MEDIUM | defer to Phase 5 / open core |
| 16 | ECC-P256 (HW or FW) | **NO** | `devices/ecc/` = error-correcting code (`common_bsv/ecc_hamming.bsv`, `devices/ecc/ldpc/`), **not** elliptic-curve | MEDIUM | defer |
| 17 | BCH | **NO** | find `*bch*` → 0 hits; `devices/onfi/InterfaceECC*.bsv` = NAND ECC, not BCH | LOW | defer |
| 18 | PMP implementation | YES (4 entries, verified) | `security/pmp_demo/pmp_demo.log`; `docs/V230_RTL_CHANGES.md` section"Phase A" (4→16 roadmap) | KNOWN LIMIT | reuse pattern; 4 entries on C-Class |
| 19 | Edge-AI accelerator RTL | **NO** | no `ai`/`npu`/`mac` hits | — | new work, Phase 3 |
| 20 | NEX-RV1 spec document | **NO** | no `docs/NEX_RV1_SPEC.md`; only `security/{foc_ref,rot_puf_demo,vega_ecosystem,bms_safety_ref}/README.md:1` mention NEX-RV1 (04_docs_refs.txt) | MEDIUM | write in Phase 1 |
| 21 | DLI 202600182 — promised deliverables | EXTERNAL | not in repo (application is outside repo) | EXTERNAL | track outside repo |
| 22 | DLI — received to date | EXTERNAL | no artefacts in repo (05_dli_chipin.txt) | EXTERNAL | confirm outside repo |
| 23 | EDA grid access (commercial) | EXTERNAL / pending | no commercial-tool artefacts in repo | LOW | open tools suffice (Pivot A within B) |
| 24 | PDK access | EXTERNAL (correct) | no PDK in repo — per Section 8, must never be committed | — | keep out of repo |
| 25 | ACT4 config reusable | **YES** | `compliance/act/nexrv1-rv64gc.yaml` (already NEX-RV1-named), `test_config.yaml`, `sail.json`, `link.ld`, `rvmodel_macros.h`, `results.txt` | LOW | copy → RV32IMAC config in Phase 4 |
| 26 | CoreMark port reusable | **YES** | `bench/coremark/{core_portme.c,start.S,link.ld,build_and_run.sh}`, `run_verilator_25iter.log`, `coremark.log` (2.30) | LOW | adapt for RV32 |
| 27 | PMP demo reusable | **YES** | `security/pmp_demo/{pmp_demo.S,pmp_demo.log,build.sh,link.ld}` | LOW | adapt to VEGA PMP |
| 28 | Verilator `--timing` TB reusable | **YES (partly)** | `tb_top.v` (460 B, repo root); `~/vtb/obj/Vtb_top` **MISSING** (07_toolchain.txt) | LOW | rebuild (~45 s) before Phase 2 |
| 29 | Spike differential script reusable | **YES** | `scripts/compare_spike.py` | LOW | adapt to rv32 |
| 30 | Toolchain complete | **YES** (−1) | 07_toolchain.txt: gcc, verilator, iverilog, yosys, sby, bsc, spike, sail, act all OK; `Vtb_top` MISSING | LOW | rebuild Vtb_top |
| 31 | FreeRTOS / Zephyr RV32 port | **NO** | 0 hits | MEDIUM | Phase 5 |
| 32 | Minimal Linux path | PARTIAL | `linux/` dir (other chat's — do not touch, Section 5 rule 2) | LOW | coordinate |
| 33 | RV32 core availability (C32) | **CHECK** | `test_soc/c64_c32/` exists (01_vega.txt); contents not yet inspected | UNKNOWN | inspect in Phase 1 — could narrow the RV32 gap |

## B. Gap analysis summary

**Blocking (gate cannot close on VEGA path):**
- VEGA ET1031 RTL + ChipIN licence not in repo (rows 1–2) → **resolved by Pivot B**.

**Non-blocking, deferred:**
- Zone B security blocks absent (rows 13–17) → **Pivot C**, RO-PUF first.
- CAN-FD absent (row 11) → Phase 2 add-on.
- NEX-RV1 spec not written (row 20) → Phase 1.
- FreeRTOS/Zephyr port absent (row 31) → Phase 5.
- `Vtb_top` binary missing (row 28) → rebuild, 45 s.

**Available and reusable:** peripherals (rows 4–10), boot path (12), PMP pattern (18), ACT4 (25), CoreMark (26), PMP demo (27), Spike diff (29), full toolchain (30).

## C. Decision

**Proceed — Pivot B + Pivot C.** See `soc/PHASE0_DECISION.md`.

## D. Next actions (Phase 1 entry)

1. Inspect `test_soc/c64_c32/` — does an RV32 core config exist? If yes, evaluate as closer-to-target fallback than RV64GC C-Class.
2. Rebuild `~/vtb/obj/Vtb_top` and confirm `tb_top.v` still runs a smoke test.
3. Write `soc/ARCHITECTURE.md` with the ASTRA → Shakti `devices/` mapping (rows 3–10) and the core-swap interface boundary (C-Class now, VEGA later).
4. Write `docs/NEX_RV1_SPEC.md` (row 20) — architecture-agnostic; RV32IMAC for VEGA, RV64GC for the C-Class reference build.
5. Confirm DLI 202600182 promised-vs-delivered outside the repo (rows 21–22).
