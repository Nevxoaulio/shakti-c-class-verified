# Handoff — Shakti C-Class Linux Boot Bringup

Base: v1.4.0 (HEAD 53484f3; main is at c6ed817 = formal handoff commit)

## Environment & paths
- hariom on Ubuntu 24.04 (`/home/hariom`)
- Toolchain: bsc-2026.01-ubuntu-24.04 (`/opt/bsc-2026.01-ubuntu-24.04`),
  iverilog, verilator, riscv64-unknown-elf-gcc, make, python3, git, gh
  (authenticated as Hariommali)
- Active repo clone: `~/c-class-gh` (SHA-256 object format)
- External clones, not vendored: `~/riscv-isa-sim` (Spike), `~/elf2hex`,
  `~/riscv-tests`
- Local original: `~/c-class`; backup: `~/c-class_backup`

## Baseline — v1.4.0 (do not regress)
- Remote: https://github.com/Nevxoaulio/shakti-c-class-verified.git
- CI green on v1.4.0 (functional check only, ~40s)
- 7 dirty `build/hw/verilog/mk*.v` files = BSV regen noise, ignore

### Verified at v1.4.0
- Functional rv64ui-p: 54/55 PASS (ma_data is spec-legal; tohost=0x539, test 668)
- `scripts/pack_mem.py` == SiFive elf2hex v1.0.1, byte-identical
- Spike diff: PASS=54 FAIL=0 SKIP=1
- BSV halt-on-tohost survives `make generate_verilog`

## Parallel-work coordination
- Formal verification: `formal/`, branch `formal-verify`, tag `v2.0.0`
- Linux boot (this): `linux/`, branch `linux-boot`, tag `v2.1.0`
- Rules:
  - Never push directly to `main`.
  - Rebase on `main` before every push.
  - Don't edit `formal/` or `docs/HANDOFF.md` (formal's file).
  - This file (`docs/HANDOFF_LINUX.md`) is the linux-boot state doc.
  - Tag only after merge-to-main is confirmed green in CI.

## Current task — Boot mainline Linux on C-Class

Goal: Linux 6.x under OpenSBI → initramfs shell → demoable boot log.
Deliverable: `linux/` directory with platform config, DTB source, build
script, captured boot log, and a "Linux Boot" section in the root README.

### Phase 0 — Feasibility gate (mandatory, do this first)
Inventory what C-Class has. Don't assume — grep the BSV and check the
generated Verilog.

- Privilege modes: S/U-mode?
- MMU: Sv39? (check `ptwalk_rv64.bsv` / `ptwalk_merged.bsv`)
- Interrupts: PLIC and CLINT (mtime/mtimecmp)
- UART: driver, base address, register map
- Boot memory map: reset fetch PC, DRAM base/size
- DTB support: anything today?

Deliverable: `linux/PHASE0_INVENTORY.md` — table of feature / present? /
file:line evidence / gap severity / decision.

Decision gate:
- All present → Phase 1
- Missing Sv39 → pivot to QEMU co-verify (adding Sv39 solo is 2-6 months)
- Missing PLIC only → minimal PLIC (100-200 lines), then Phase 1
- Missing CLINT only → minimal CLINT (~50 lines), then Phase 1
- Missing UART only → minimal 16550 (~150 lines), then Phase 1
- Multiple missing → QEMU co-verify + `linux/PHASE0_GAPS.md`

### Phase 1 — OpenSBI banner (weeks 2-3)
- Clone OpenSBI externally to `~/opensbi` (not vendored).
- Build with a generic RV64 platform config; load at reset PC.
- Deliverable: `linux/opensbi_boot.log` showing the banner and SBI probe.

### Phase 2 — Linux kernel boot (weeks 3-5)
- Clone Linux externally to `~/linux`.
- `ARCH=riscv CROSS_COMPILE=riscv64-unknown-elf- defconfig`, trim
  unsupported extensions, enable `CONFIG_RISCV_SBI`, `CONFIG_SERIAL_8250`
  (if 16550), `CONFIG_RISCV_TIMER`.
- DTB: see `boot/c-class.dts` / `boot/c-class.dtb` / `boot/config.c-class`
  (pre-existing — verify and reuse if usable).
- Bundle: OpenSBI at 0x80000000 + kernel at 0x80200000 + DTB at kernel end.
- Deliverable: `linux/linux_boot.log` reaching "Linux version 6.x" +
  "Run /init as init process".

### Phase 3 — BusyBox shell (weeks 5-6)
- Build minimal BusyBox initramfs (or buildroot riscv64 config, cloned
  externally).
- Deliverable: `linux/shell_demo.log` with a shell prompt and a couple of
  commands (uname, ls, cat /proc/cpuinfo).

### Phase 4 — Docs, CI, release (weeks 6-7)
- `linux/README.md` — reproduction steps.
- `linux/build_blob.sh` — one-command build of the combined blob.
- Root README: "Linux boot" section with the shell capture.
- CI job that builds the blob (QEMU-based sanity check is enough; boot
  itself is demonstrated in the captured log).
- Tag `v2.1.0`, merge `linux-boot` → `main`, push tag, release.

### Done-state for the milestone
- `linux/` in the repo with `PHASE0_INVENTORY.md`, `opensbi_boot.log`,
  `linux_boot.log`, `shell_demo.log`, `build_blob.sh`, `README.md`, `.dts`.
- Root README has a "Linux Boot" section with the shell capture.
- Functional (54/55) and differential (PASS=54) still green — no regressions.
- Release tagged and published.
- Any added small IP (e.g. UART) has its own section in the methodology doc
  and unit tests.

## Fallback — QEMU co-verification
If Phase 0 shows missing Sv39 (or multiple peripherals):
- Clone QEMU externally, configure riscv64-softmmu target.
- Run each rv64ui-p-* ELF with `-d in_asm,cpu -D qemu.log` (or QEMU plugin
  emitting Spike-format commit log).
- `scripts/compare_qemu.py` — mirror `compare_spike.py`, different log parser.
  Same `--stop-at-tohost` semantics.
- Report PASS/FAIL per test (expect 54/55 — same ma_data handling).
- Bonus: if QEMU disagrees with Spike, triage against spec; upstream fix if
  it's a QEMU bug.
- Deliverable: `qemu/` with script + report; methodology doc update adding
  QEMU as second reference model.

## What NOT to do
- No direct push to `main` — work on `linux-boot`, merge at milestone.
- Don't edit `formal/` or `docs/HANDOFF.md`.
- Don't vendor `opensbi`, `linux`, `buildroot`, `qemu` — clone to `~/`.
  Repo holds configs, DTB sources, build scripts, captured logs only.
- Don't regress v1.4.0 results (54/55 functional, PASS=54 differential,
  BSV halt, pack_mem.py cross-check).
- No force-push, no tag rewrite, don't delete v1.0.0–v1.4.0.
- No SVA/assertions — formal's territory.
- No "Linux boots" claim without a captured log showing the shell prompt.

## Key references
- `docs/HANDOFF.md` — prior session state and full fix list (v1.4.0).
- `docs/VERIFICATION_METHODOLOGY.md` — current verification state.
- `src/ccore_types.bsv` — `CommitLogPacket`, `Privilege_mode`, CSR wires.
- `test_soc/c64_c32/TbSoc.bsv` — `write_dump_file`, `rg_tohost_halt`.
- `test_soc/c64_c32/Soc.bsv` — SoC wiring: UART, CLINT, bootrom, BRAM.
- `test_soc/c64_c32/Soc.defines` — memory map.
- `boot/c-class.dts`, `boot/c-class.dtb`, `boot/config.c-class` — pre-existing
  DTB artifacts, investigate origin and usability.
- `scripts/pack_mem.py`, `scripts/compare_spike.py` — existing harness.
- RISC-V Privileged Spec §3–§5; OpenSBI docs; Linux `Documentation/riscv/`.

## Working rules
- Evidence-first: every claim backed by command output or file:line.
- Back up verified files before editing; small commits, one concern each.
- Tag every milestone; no history rewrite; no regressing tagged results.
- Update this file at the end of each work session.

## Phase 0 findings so far (partial grep, 2026-12-18)

Notes from a first grep pass. `rg` isn't installed on this machine; used
`grep -rniE` instead. Confirm each line before finalising the table.

- **S/U-mode**: present.
  `src/ccore_types.bsv:47-49` (ecall from M/S/U), `:305,361`
  (`Privilege_mode` regs), `:752-758` (`ifdef user/supervisor/machine`
  bitfields). `src/decoder.bsv:101-106` has `m_enabled` / `s_enabled` /
  `u_enabled` gating.

- **CSR delegation + S-CSRs**: present.
  `src/ccore_types.bsv:287` (`csr_mideleg`), `:309-310`
  (`csr_mstatus`, `csr_sstatus`). `src/decoder.bsv:124,129` reference
  `medeleg`/`mideleg`. `sret`/`mret` decoded at `decoder.bsv:532,685`
  and executed in `src/stage5.bsv:329`. `satp` wired to the PTW in
  `src/ccore.bsv:502-506`.

- **MMU**: strong.
  `caches_mmu/src/tlbs/` contains `fa_itlb.bsv`, `fa_dtlb.bsv`,
  `ptwalk_rv64.bsv`, `ptwalk_merged.bsv`, `ptwalk_hypervisor.bsv`.
  `src/ccore.bsv:139` instantiates `mkptwalk`. Need to confirm Sv39
  specifically (open `ptwalk_rv64.bsv` / `ptwalk_merged.bsv` and grep
  for `vpn`, `ppn`, `VPN_BITS`, `PPN_BITS`, `Sv39`, `sv39`).
  `caches_mmu/src/pmp/pmp_func.bsv` exists; PMP present.

- **CLINT**: present.
  `devices/clint/`, instantiated at `test_soc/c64_c32/Soc.bsv:122`
  (`mkclint_axi4`), base `ClintBase 'h0200_0000` in
  `test_soc/c64_c32/Soc.defines:35-36`, wired to cores via
  `sb_clint_mtip`/`sb_clint_mtime` at `Soc.bsv:200-201` and
  `sb_clint_msip` at `:214-219`.

- **UART**: present.
  `devices/uart_v2/`, instantiated at `test_soc/c64_c32/Soc.bsv:121`
  (`mkuart_axi4`), base `UartBase 'h11300` / `UartEnd 'h11340` in
  `Soc.defines:33-34`. Register layout not yet checked — verify whether
  it's NS16550-compatible (driver choice for Linux) or the custom UART
  v2 map.

- **PLIC**: missing in `c64_c32` SoC, present elsewhere.
  `test_soc/c64_c32/Soc.bsv:204-211` ties `sb_plic_meip(0)` /
  `sb_plic_seip(0)` to constants — no PLIC wired in. `devices/plic/`
  and `devices/riscv-plic/` exist. `test_soc/nexys_video/Soc.defines:
  141-142` sets `PLICBase 'h0C00_0000`. **Gap to close** — Linux can
  boot without an external IRQ source (CLINT timer covers scheduler
  tick), but userspace/drivers will want one. Decide in Phase 0:
  wire a PLIC into `Soc.bsv`, or boot without external IRQs and note it.

- **Boot / memory map**:
  reset fetch PC = `MemoryBase` (see `test_soc/nexys_video/TbSoc.bsv:94`
  and `ccore_params.defines`); bootrom at `BootRomBase 'h0000_1000`
  (`Soc.defines:31-32`); main RAM is BRAM loaded from `code.mem` at
  `MemoryBase` (`Soc.bsv:124-125`). Confirm size (search `Addr_space`
  and `MemoryBase`/`MemoryEnd` in `ccore_params.defines`).

- **DTB**: **already present** — `boot/c-class.dts`, `boot/c-class.dtb`,
  `boot/config.c-class`, `boot/boot.hex`, `boot/Makefile`,
  `boot/Makefile.inc`. Investigate origin: may be usable as-is or a
  starting point. This may save most of the Phase 2 DTB work.

### Phase 0 verdict (pending final confirmation)
Sv39 likely present (verify in `ptwalk_rv64.bsv`). UART + CLINT present.
PLIC absent from c64_c32 SoC — treat as a small config gap, not a pivot
trigger. DTB already exists — verify it. Not currently a QEMU-fallback
situation. Proceed to finalise `linux/PHASE0_INVENTORY.md` and start
Phase 1 (OpenSBI build + banner) once Sv39 and the UART register map
are confirmed.

## Picking this up
1. `cd ~/c-class-gh && git checkout linux-boot`
2. Re-run the grep inventory (see below) to fill gaps: Sv39 confirmation,
   UART register map, `MemoryBase`/`MemoryEnd` values.
3. Write `linux/PHASE0_INVENTORY.md` from the findings above.
4. Start Phase 1.

Inventory command used (grep, not rg):

    grep -rniE "Privilege_mode|medeleg|mideleg|satp|sret|mret" src/ test_soc/
    grep -rniE "sv39|sv32|sv48|ptw|tlb|vpn|ppn|pmp" src/ caches_mmu/src/ test_soc/
    grep -rniE "plic|clint|mtime|mtimecmp|interrupt" test_soc/ devices/
    grep -rniE "uart|serial|16550" test_soc/ devices/
    grep -rniE "BootRomBase|MemoryBase|MemoryEnd|Addr_space" test_soc/ src/
