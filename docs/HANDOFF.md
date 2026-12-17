# HANDOFF CONTEXT: Shakti C-Class — Formal Verification (v1.4.0 → v2.0.0)

## Environment & Paths
- User/OS: `hariom` on Ubuntu (resolute, PEP 668 — system pip blocked; use
  venv or `--break-system-packages` for Python packages)
- Toolchain: `bsc-2026.01-ubuntu-24.04` (`/opt/bsc-2026.01-ubuntu-24.04`),
  `iverilog`, `verilator`, `riscv64-unknown-elf-gcc` (incl. `nm`, `objcopy`,
  `objdump`), `make`, `python3` (3.14), `git`, `gh` (authed as `Hariommali`).
- Formal toolchain (**installed this session**):
  - `yosys 0.52` (`/usr/bin/yosys`)
  - `yosys-smtbmc` (`/usr/bin/yosys-smtbmc`)
  - `z3 4.13.3`
  - `boolector` (apt)
  - **`sby v0.72`** (`/usr/local/bin/sby`) — installed **from source**
    (`git clone https://github.com/YosysHQ/sby && cd sby && sudo make install`).
    Note: `sby` is **not** on PyPI; `pipx install sby` and `apt install sby`
    both fail. Source install is the only path.
- Python dep `Verilog_VCD` **not installed** — `pip install --user` blocked by
  PEP 668. Needed only for VCD dumping (not for proof execution). Install via:
  `python3 -m venv ~/.venv-rvformal && ~/.venv-rvformal/bin/pip install Verilog_VCD`
- Local original repo (SHA-1): `~/c-class`
- **Active GitHub repo clone (SHA-256): `~/c-class-gh`**
- Backup of early fixes: `~/c-class_backup`
- Cloned tests: `~/riscv-tests` (`rv64ui-p-*` ELFs in `~/riscv-tests/isa/`)
- External reference tools (do NOT vendor): `~/riscv-isa-sim` (Spike),
  `~/elf2hex` (SiFive reference packer)
- External formal tools (do NOT vendor): `~/riscv-formal` (YosysHQ, cloned
  `--depth 1`; cores present: `picorv32`, `nerv`, `serv`, `VexRiscv`),
  `~/riscv-arch-test` (from `riscv-non-isa/` — **not** `riscv-software-src/`,
  that path no longer exists; this is Week 3–4 material, not Week 1).

## GitHub Repo State (as of v1.4.0)
- Remote: `https://github.com/Nevxoaulio/shakti-c-class-verified.git`
- Branch: `main`, **HEAD = `53484f3` (tag: `v1.4.0`)**
- GitHub repo uses **SHA-256** object format. CI checkout needs:

~~~yaml
uses: actions/checkout@v4
with:
  fetch-depth: 0
env:
  GIT_DEFAULT_HASH: sha256
~~~

- Workflow: `.github/workflows/verify.yml` — **green ✅** on `v1.4.0`
  (only checks functional `tohost @ 0x80001000 = 1`; ~40s runtime)
- Release `v1.4.0` published with asset `full_suite_v6.txt`
- Tags: `v1.0.0` (build) → `v1.1.0` (fence/fence_i) →
  `v1.2.0` (differential) → `v1.3.0` (ld_st PASS) →
  **`v1.4.0` (BSV-source halt)**
- Unstaged in working tree: 7 `build/hw/verilog/mk*.v` files (BSV regen
  noise — ignore, do not commit)

## Verified Current Results (do not regress)
- **Layer 1 — Functional (`rv64ui-p`):** **54 / 55 PASS**.
  `rv64ui-p-ma_data` is documented spec-legal (`tohost = 0x539`, test 668;
  traps misaligned per RISC-V Unprivileged Spec §2.6).
- **Layer 2 — Tooling cross-check:** `scripts/pack_mem.py` output ==
  SiFive `elf2hex` v1.0.1, **byte-identical** (521 lines, 64-bit words).
  Reproducer: `scripts/verify_pack_mem_against_elf2hex.sh` (exit 3 = SKIP
  if elf2hex missing).
- **Layer 3 — Differential vs Spike:** **PASS=54 FAIL=0 SKIP=1**
  (~4 min). Reproducer: `scripts/run_diff_verify.sh`.
  - `rv64ui-p-add`: **509/509** commits match Spike
  - `rv64ui-p-ld_st`: **1454/1454** commits match Spike
  - Only `ma_data` skipped (both Spike default and DUT trap)
- **Halt-on-tohost** lives in **BSV source**:
  `test_soc/c64_c32/TbSoc.bsv` (`write_dump_file` rule, `rg_tohost_halt`
  reg — survives `make generate_verilog`).
- **Docs:** `docs/VERIFICATION_METHODOLOGY.md` (§1 functional, §2 tooling
  cross-check, §3 differential, §4 BSV halt, §5 known exclusions,
  §6 reproduce).

## All Fixes Applied (do not regress)
1. `fence` fixed (`src/decoder.bsv`) — removed `Fence` from `microtrap`;
   `rd=0`, `rs1=0`, `imm=0` for FENCE/FENCE.I.
2. `fence_i` fixed (`src/stage3.bsv` + `caches_mmu/src/dcache/dcache1rw.bsv`)
   — bypass misaligned trap for Fence/FenceI; dcache waits for dirty
   writeback response before completing.
3. `BRAM1Load.v` recovered from git blob `ee7d806`.
4. Bootloader `scripts/gen_boot.sh`: `boot.LSB` / `boot.MSB` interleaved,
   8193 lines each.
5. 64-bit `code.mem` + `scripts/pack_mem.py --from-elf <elf>`; add
   `-o/--output` flag.
6. `tb_top.v`: 100 MHz clock, `RST_N` low 1000 cycles (`#10000`).
7. `TOHOST_HALT` in BSV: `test_soc/c64_c32/TbSoc.bsv`, `write_dump_file`
   rule, `Reg#(Bool) rg_tohost_halt <- mkReg(False)`. Set when
   `Store && (size==2||size==3) && data[31:0]==1 && (address==0x80001000
   || address==0x80002000)`. Halt next cycle: `$display("TOHOST_HALT")`,
   `$finish(0)`. `scripts/tohost_halt.patch` removed (historical copy at
   `git show v1.3.0:scripts/tohost_halt.patch`).
8. `scripts/run_diff_verify.sh`: per-test tohost from ELF via
   `riscv64-unknown-elf-nm`; passes `+tohost_addr=` to `vvp` and
   `--tohost-addr` to `compare_spike.py`.
9. `scripts/compare_spike.py`: `--tohost-addr` CLI arg (default
   `0x80001000`); `--stop-at-tohost` halts on first `mem <addr> 1`.
10. Build gotchas: never `-B` to `make generate_verilog`; after `make
    clean`, recreate `build/hw/intermediate` + `build/hw/verilog`;
    ~450 BSV warnings are normal — check only `^Error:|BSC COMPILE ERROR|
    Fatal error|S0092`.

## Repo Decision for This Project (IMPORTANT)
- **Do NOT create a new repo.** Formal verification of C-Class lives
  in `shakti-c-class-verified/formal/`.
- **Do NOT vendor** `riscv-formal`, `riscv-arch-test`, `riscv-isa-sim`,
  `elf2hex`, `riscv-tests`. Clone them externally to `~/`.
- After proofs pass, optionally PR the `c-class` core config upstream to
  `YosysHQ/riscv-formal/cores/` (contribution, not a repo).

## Immediate Next Task — Formal ISA Compliance (v2.0.0)

Goal: formal compliance sign-off for the C-Class core against
RV64IMAFDC using YosysHQ's `riscv-formal`, plus functional pass of
`riscv-arch-test`, published as a formal compliance report in the repo.

### Week-1 concrete steps
1. Install tools (**done**): `yosys 0.52`, `z3 4.13.3`, `boolector`,
   `yosys-smtbmc`, `sby v0.72` (source install — see Environment above).
2. Clone external tools (NOT into the repo) (**done**):

~~~bash
cd ~
git clone https://github.com/YosysHQ/riscv-formal
git clone https://github.com/riscv-non-isa/riscv-arch-test
~~~

   Note: `riscv-arch-test` lives at `riscv-non-isa/`, not
   `riscv-software-src/` — the repo was moved.
3. Read `~/riscv-formal/README.md` and the **reStructuredText** docs in
   `~/riscv-formal/docs/source/` — `AddingCore.rst`, `rvfi.rst`,
   `procedure.rst`, `quickstart.rst`. (`AddingCore.md` does not exist —
   docs are RST, not Markdown.) Inspect `cores/picorv32/` to learn the
   RVFI wrapper pattern.
4. Create `~/c-class-gh/formal/` with:
   - `formal/core/` — wrapper module that instantiates the C-Class RTL
     and exposes RVFI signals (`rvfi_valid`, `rvfi_order`, `rvfi_insn`,
     `rvfi_pc_rdata`, `rvfi_rs1_*`, `rvfi_rd_*`, `rvfi_mem_*`).
     This is the main engineering work: mapping C-Class's commit trace
     (`soc_soc_sb.commitlog` / `CommitLogPacket` in `src/ccore_types.bsv`)
     onto RVFI. Trace format is documented in
     `docs/VERIFICATION_METHODOLOGY.md` §3.
   - `formal/config/` — `rv64imafdc` config for riscv-formal.
   - `formal/properties/` — only spec-derived properties NOT already
     covered by riscv-formal's `insn_*` suite (spec-first; do not
     transliterate RTL).
   - `formal/run.sh` — one-shot `sby` invocation for the `insn_*` suite.
5. First proof target: `insn_add` (single instruction, minimal RVFI).
   Get that to prove before scaling.

### Week 2–4
- Scale through `insn_*` (RV64I first, then M, A, F, D, C).
- Run `riscv-arch-test` functionally against C-Class ELFs (pack with
  `scripts/pack_mem.py --from-elf`, simulate with `vvp +rtldump`,
  parse signature via existing harness pattern).
- Document every proof: proven / bounded / counterexample. Honest
  reporting beats inflated claims.
- Write `docs/FORMAL_COMPLIANCE.md` with property list, proof status,
  tool versions, and known gaps. Update `README.md` with a
  "Formal compliance" section.
- Tag `v2.0.0` when the report is complete and CI still green.

### Done-state for v2.0.0
- `formal/` in repo, `sby` runs reproducibly (fresh clone + tool install).
- `docs/FORMAL_COMPLIANCE.md` published.
- Functional + differential layers still green (no regression).
- Optional: PR to `YosysHQ/riscv-formal/cores/` with the C-Class config.

## What NOT to do
- Do not write SVA from the RTL — properties must come from the RISC-V
  specs. Grep the spec for "shall", "must", "reserved".
- Do not commit `~/riscv-formal`, `~/riscv-arch-test` build outputs.
- Do not create a separate `shakti-c-class-formal` repo.
- Do not move `scripts/compare_spike.py`, `run_diff_verify.sh`,
  `verify_pack_mem_against_elf2hex.sh` — they stay where they are.
- Do not regress `v1.4.0` results: 54/55 functional, PASS=54 differential,
  BSV-source halt in `TbSoc.bsv`.
- Do not force-push, rewrite tags, or delete `v1.0.0`–`v1.4.0`.

## Key References
- RISC-V Unprivileged Spec §2.6 (misaligned), §2–§27 (ISA)
- RISC-V Privileged Spec §3 (machine mode)
- `~/riscv-formal/README.md`
- `~/riscv-formal/docs/source/AddingCore.rst`
- `~/riscv-formal/docs/source/rvfi.rst` (RVFI signal definitions)
- `~/riscv-formal/docs/source/procedure.rst` (check procedure)
- `~/riscv-formal/cores/picorv32/wrapper.sv` (reference wrapper)
- `~/riscv-formal/cores/picorv32/checks.cfg` (reference check config)
- `src/ccore_types.bsv` (`CommitLogPacket`, `CommitLogMem`,
  `CommitLogType`, `Privilege_mode`)
- `test_soc/c64_c32/TbSoc.bsv` (`write_dump_file` rule, `rg_tohost_halt`)
- `docs/VERIFICATION_METHODOLOGY.md` (current verification state)
- `docs/HANDOFF.md` (this file)

## Working Rules (same as v1.0–v1.4)
- Propose commands, don't assume — run and paste outputs.
- Before editing any verified file: `cp <file> /tmp/<file>.bak-$(date +%s)`
  or confirm the file is behind a git tag.
- Small commits; one concern per commit; tag every milestone.
- Evidence-first: every claim needs a command output or a file path.
- Never regress a tagged milestone; never rewrite history.
- When uncertain, ask — the team's time is cheaper than a broken build.
