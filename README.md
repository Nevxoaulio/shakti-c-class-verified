<div class="title-block" style="text-align: center;" align="center">

[![License](https://img.shields.io/badge/License-BSD%203--Clause-blue.svg)](LICENSE.iitm)
[![Verify Build](https://github.com/Nevxoaulio/shakti-c-class-verified/actions/workflows/verify.yml/badge.svg)](https://github.com/Nevxoaulio/shakti-c-class-verified/actions/workflows/verify.yml)
# Shakti C-Class RISC-V — Verified BSC 2026.01 Build
</div>

---


## Bharat Edge-AI SoC Reference Platform (v3.0.0)

This branch contains the completed Bharat Edge-AI SoC reference platform:

- Architecture: `soc/ARCHITECTURE.md`
- Edge-AI accelerator: `ai_accel/README.md`
- Software BSP and demos: `software/README.md`
- Verification report: `docs/BHARAT_EDGE_AI_SOC_VERIFICATION.md`
- Getting started: `docs/BHARAT_EDGE_AI_SOC_GETTING_STARTED.md`
- Release notes: `docs/RELEASE_NOTES_v3.0.0.md`
- Eval board BOM/layout: `hardware/BOM.csv`, `hardware/PCB_LAYOUT.md`

Status: 49/49 project tasks recorded in `soc/PROGRESS.md`; release tag `v3.0.0`.
Reference core build: C32IMACSU (RV32) via `soc/scripts/build_c32_rv32.sh`.
Production target: C-DAC VEGA ET1031 (RV32IMAC) swap-in when RTL is available.

Licensing: v3.0.0 additions are under Apache-2.0 (`LICENSE`). Upstream Shakti C-Class sources remain under BSD-3-Clause (`LICENSE.iitm`).

The sections below document the verified C-Class RV64 baseline; v3.0.0 platform additions are summarized above.

## Linux Boot Milestone (branch `linux-boot`)

End-to-end Linux 7.x boot on the Shakti C-Class RV64 core under Verilator.

| Phase | Status | Evidence |
|---|---|---|
| Phase 1 — OpenSBI v1.4 banner + `mret` handoff | ✅ 100% | `linux/opensbi_boot.log` |
| Phase 2 — Linux kernel boot | ✅ 100% | `linux/linux_boot.log` — `Linux version 7.4.0...`, `cpuidle: using governor menu` |
| Phase 3 — BusyBox initramfs shell | ✅ 100% | `linux/shell_demo.log` — `/init`, BusyBox, `USERSPACE TEST DONE` |
| Phase 4 — docs/CI/tag | ✅ 100% | `linux/README.md`, CI workflow, tag `v2.1.0` |

- Details: `linux/README.md`
- OpenSBI patches summary: `linux/opensbi_patches.md`
- Workaround: D-cache disabled (`.ma_cache_enable_c(1'b0)`) due to a dirty write-back bug; slow boot.
- Exact patch set/config/rootfs recipe kept private / commercial license on request.

## Verified Build, Boot & Test Suite (BSC 2026.01 + Icarus Verilog)

Verified build of the **Shakti C-Class** RISC-V core from Bluespec BSV sources on Ubuntu 24.04 with **BSC 2026.01** and **Icarus Verilog**.

### Verified Boot Trace (`vvp sim +rtldump`)

~~~text
core   0: 3 0x0000000000001000 (0x800002b7) x5 0xffffffff80000000   # lui  t0, 0x80000 (RV64 sign-ext)
core   0: 3 0x0000000000001004 (0x02029293) x5 0x8000000000000000   # slli t0, 32
core   0: 3 0x0000000000001008 (0x0202d293) x5 0x0000000080000000   # srli t0, 32
core   0: 3 0x000000000000100c (0x00028067)                          # jr   t0
core   0: 3 0x0000000080000000 (0x0500006f)                          # j    +0x50 (rv64ui-p-add entry)
core   0: 3 0x0000000080000050 (0x00000093) x1 0x0000000000000000    # reg init
~~~

### Verified `rv64ui-p` Test Suite: **54 / 55 PASS**

- **54 PASS**: All RV64I ALU, branches, loads/stores, shifts, `jal/jalr`, `fence`, `fence_i`, `ld_st`, `simple`, etc.
- **1 FAIL**: `rv64ui-p-ma_data` (`tohost = 0x539`) — traps misaligned loads/stores (`Load_addr_misaligned` / `Store_addr_misaligned` in `src/stage3.bsv`), compliant with RISC-V Unprivileged Spec Section 2.6. Hardware split-access LSU is not enabled in this config.

Full results in `suite_results.txt`.


---

## Differential Verification vs Spike (`riscv-isa-sim`)

`scripts/compare_spike.py` diffs Spike's commit log against the C-Class
RTL `rtl.dump` trace commit-by-commit (PC, register write, memory write).
On `rv64ui-p-add`, all **509 committed instructions match exactly** (exit 0).

**Full `rv64ui-p` differential suite:** `PASS=54 FAIL=0 SKIP=1` (~4 min).
Skipped: `rv64ui-p-ma_data` (test expects hardware misaligned-access
support; both Spike default and the DUT trap it — see methodology Section 5).
`rv64ui-p-ld_st` is now PASS: its tohost at `0x80002000` is resolved
per-test from the ELF symbol table. See `docs/VERIFICATION_METHODOLOGY.md`.

**Tooling cross-check:** `scripts/pack_mem.py` output is byte-identical
to SiFive's `elf2hex` v1.0.1 on `rv64ui-p-add` (521 lines, 64-bit words).
`elf2hex` is an external, optional reference oracle — not vendored; the
cross-check script exits 3 (SKIP) if not installed.

Reproduce:

    # single test
    bash scripts/run_diff_verify.sh --one add

    # full suite
    bash scripts/run_diff_verify.sh

---

## Quick Start

~~~bash
# 1. Build Verilog from BSV (~4 min cold)
make clean
rm -rf build/hw/intermediate/* build/hw/verilog/* obj_dir
find . -type f \( -name '*.bo' -o -name '*.ba' -o -name '*.bi' \) -delete
make generate_verilog 2>&1 | tee gen_verilog.log

# 2. Generate bootloader halves
./scripts/gen_boot.sh

# 3. Compile + simulate (default code.mem = rv64ui-p-add)
./scripts/run_sim.sh
~~~

---

## Fixes Applied in This Fork

1. **`fence` fixed (`src/decoder.bsv`)**: Removed `Fence` from `microtrap`; forced `rd=0`, `rs1=0`, `immediate=0` for `FENCE` / `FENCE.I`.
2. **`fence_i` fixed (`src/stage3.bsv` + `caches_mmu/src/dcache/dcache1rw.bsv`)**: Bypassed misaligned trap for Fence/FenceI; dcache fence waits for dirty writeback response (`rg_fence_pending`) before completing.
3. **RV64 `lui` sign-extension**: Bootloader uses `lui; slli 32; srli 32; jr` to reach `0x80000000`.
4. **Interleaved `boot.LSB` / `boot.MSB`**: Even addresses in LSB, odd in MSB; 8193 lines each.
5. **64-bit `code.mem`**: 16 hex digits/line (2 instructions) for `BRAM2BELoad` (`DATA_WIDTH=64`).
6. **Reset >= 512 cycles**: `tb_top.v` holds `RST_N` low for 1000 cycles.
7. **Recovered `BRAM1Load.v`**: Restored from git blob `ee7d806` (`src/common_verilog/BRAM1Load.v`).
8. **Single copy of `bram_1rw_rf.v`**: Use `common_verilog/` copies only.
9. **SHA-256 CI**: `verify.yml` uses `GIT_DEFAULT_HASH=sha256` and checks `tohost = 1`.

---

## Original Upstream Documentation & Credits

Original upstream project: [gitlab.com/shaktiproject/cores/c-class](https://gitlab.com/shaktiproject/cores/c-class)

C-Class is a member of the [SHAKTI](https://shakti.org.in) family of processors from **IIT Madras and CDAC**.

### Original Contributors (in alphabetical order of last name)
- Rahul Bodduna
- Neel Gala
- Vinod Ganesan
- Paul George
- Aditya Govardhan
- Mouna Krishna
- Arjun Menon
- Poovarasan M
- Varun Parsai
- Girinath P
- Deepa N Sarma
- Sadhana S
- Snehashri S
- Aditya Terkar
- Sugandha Tiwari

Contact: **shakti.iitm@gmail.com**

## License
Upstream Shakti C-Class sources: BSD-3-Clause, see `LICENSE.iitm`.
v3.0.0 Bharat Edge-AI SoC additions: Apache-2.0, see `LICENSE`.

## Commercial Licensing & Contact

The exact patch set, kernel configuration, integration scripts, and rootfs recipe for the Linux boot milestone are available under a commercial license.

- **Company:** Nevxoaulio Ventures (OPC) Private Limited
- **Contact:** Open a GitHub issue titled **"Commercial License Inquiry"**, email **hariom@nevxoaulio.com**, or reach out via GitHub profile **@Hariommali**.

The public logs and documentation in [`linux/`](linux/) are provided as evidence for evaluation.
