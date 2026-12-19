# v2.3.0 — RTL changes required to push ACT RV64GC from 70% → 100%

**Baseline (v2.2.0): 443/624 PASS (70%).**
**Config-only ceiling: ~447/624 (72%)** — all software paths exhausted.
**Remaining 181 fails need BSV RTL modifications.**

## Fail breakdown + what each needs

| Category | Count | Required change | Est. effort |
|---|---|---|---|
| priv/PMP | 78 | Add 12 PMP entries (4 → 16) | 2-3h BSV + reverify |
| priv/Sv | 50 | Implement Priv 1.12 CSRs (menvcfg.ADUE, Svadu) | 4-6h |
| priv/Sm | 21 | Add mconfigptr, mstatush, menvcfg | 2h (overlaps Sv) |
| priv/Exceptions | 10 | Change `hw_data_misaligned_support: true` + RTL handling | 6-8h |
| rv64i/I | 4 | Investigate (should pass; possible real bug) | 1-2h debug |
| Svade + Sstvala | 4 | Add extensions (mtval-always-write, A/D-update traps) | 2h |
| Zalrsc + Zihpm + Interrupts | 6 | LR/SC reservation tune / HPM counters / re-enable interrupts | 2-3h |
| S + U + ZicsrF | 8 | Mixed priv 1.12 CSR + delegation | 2-4h |
| **Total RTL effort** | **~181** | | **~20-25h focused** |

## Recommended path (priority order)

### Phase A: PMP 4 → 16 (+78 tests, biggest single win)
- `csrbox_bsv/csrbox.bsv`: `Vector#(4, Bit#(8)) mv_pmpcfg` → `Vector#(16, ...)`; same for `mv_pmpaddr`
- `csrbox_bsv/csrbox_grp1.bsv`: add pmpcfg2/3 (8 more cfg bits) + pmpaddr4-15
- `riscv-config` yaml: `pmp.count: 16` (granularity 4 unchanged)
- Find/update `` `pmpentries `` macro — grep `src/*.bsv` for the define
- Regenerate: `make generate_verilog` + `make generate_boot_files`
- Verify: rv64ui-p differential must stay 54/55 (regression check)
- Rerun ACT: expect ~+78 passes → **521/624 (83%)**
- Commit as **v2.3.0-rc1**

### Phase B: Priv 1.12 CSRs (+70 tests)
- Add to `riscv-config`:
  - `mconfigptr` (0xF15, RO 0)
  - `mstatush` (0x310, RO 0)
  - `menvcfg` (0x30A) with ADUE bit for Svadu
  - `senvcfg` (0x10A)
  - `Privilege_Spec_Version: '1.12'`
- Regenerate CSRs + Verilog; verify differential stays 54/55
- Rerun ACT → ~**590/624 (95%)**
- Commit as **v2.3.0-rc2**

### Phase C: Misaligned LDST hardware (+10 tests)
- `hw_data_misaligned_support: true` + implement split-load/store in `src/stage3.bsv` / LSU
- **Major change** — risks regressing other areas; verify the whole rv64ui-p suite
- Rerun ACT → ~**600+/624**
- Commit as **v2.3.0-rc3**

### Phase D: Remaining (~20 tests)
- Svade, Sstvala, Svbare — extension flags + A/D trap semantics
- Zalrsc — `LRSC_RESERVATION_STRATEGY` tune in yaml
- Zihpm — HPM counter count (declare 3-6 only, skip 7-31)
- **rv64i/I 4 fails** — highest priority (base I-extension must pass — could be a real bug)
- Interrupts 2 fails — re-enable `*_INTR_IMPL=true` + define `RVMODEL_SET_MEXT_INT` (CLINT-based)

### Final: tag v2.3.0 at 100% (or best achievable)

## Infrastructure that already works (reusable, in tree)
- ACT4 + Sail 0.17.1 + Verilator flow: `compliance/act/`
- Runner script + halt patches:
  - `build/hw/verilog/mkTbSoc.v` — halt addr `0x80000010`, `$fflush(dump)`
  - `build/hw/verilog/mk_csrbox.v` — `customcontrol = 64'd23`
  - `build/hw/verilog/mkicache.v` — icache `$finish` disabled
  - `~/act/tests/env/rvtest_setup.h` — `mhpmevent*` writes skipped (Phase 2a workaround)
- 2496 ELFs build in ~5 min at `-j8`
- 624-test run in ~15 min at `-P12`

## Verification discipline
Every RTL change → run `scripts/run_diff_verify.sh` (rv64ui-p differential) → **must stay 54/55** before committing.
The Spike differential is the guardrail against breaking existing behaviour.

## Cloud option for RTL iteration
Kaggle Notebooks (9h sessions, 30 GB RAM) or GitHub Codespaces (60h/mo) are much faster for the
compile-4-tests-tweak-repeat loop (~50× per session). Use for Phase A/B/C iterations.
Colab is usable but less reliable (~90 min idle disconnect).

## Files referenced
- ACT config: `compliance/act/` (yaml, rvmodel_macros, link.ld, sail.json, test_config)
- Full results: `compliance/act/results.txt`
- Fail analysis: `compliance/arch_test_report.md`
- Baseline numbers: `docs/C_CLASS_DATASHEET.md`
