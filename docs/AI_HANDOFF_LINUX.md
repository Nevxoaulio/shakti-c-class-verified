# HANDOFF CONTEXT: Shakti C-Class — Linux Boot Bringup (post-v1.4.0)

## Environment & Paths
- User/OS: `hariom` on Ubuntu 24.04 (`/home/hariom`)
- Toolchain: `bsc-2026.01-ubuntu-24.04` (`/opt/bsc-2026.01-ubuntu-24.04`),
  `iverilog`, `verilator`, `riscv64-unknown-elf-gcc`, `make`, `python3`, `git`, `gh`
- Active repo clone: `~/c-class-gh` (SHA-256 object format)
- External clones (do NOT vendor): `~/riscv-isa-sim`, `~/elf2hex`, `~/riscv-tests`
- Local original: `~/c-class`; backup: `~/c-class_backup`

## Baseline = v1.4.0 (HEAD 53484f3; main now at c6ed817 = formal handoff)
- Remote: https://github.com/Nevxoaulio/shakti-c-class-verified.git
- CI green on v1.4.0 (functional check only)
- 7 `build/hw/verilog/mk*.v` dirty = BSV regen noise, ignore

## Verified at v1.4.0 (do not regress)
- Functional rv64ui-p: 54/55 PASS (ma_data spec-legal, tohost=0x539, test 668)
- pack_mem.py == elf2hex v1.0.1 byte-identical
- Spike diff: PASS=54 FAIL=0 SKIP=1
- BSV halt-on-tohost survives regen

## PARALLEL-WORK COORDINATION
- Formal chat: `formal/`, branch `formal-verify`, tag `v2.0.0`
- This chat: `linux/`, branch `linux-boot`, tag `v2.1.0`
- Rules: never push `main`; rebase on `main` before every push; don't edit
  `formal/` or `docs/HANDOFF.md` (formal's state file). This file is yours.
  Note: formal handoff is named `docs/HANDOFF.md` (not AI_HANDOFF.md).

## Immediate Next Task — Boot mainline Linux on C-Class
Goal: Linux 6.x under OpenSBI → initramfs shell → demoable boot log.
Deliverable: `linux/` dir (platform config, DTB, build script, logs) + README section.

### Phase 0 — Feasibility Gate (MANDATORY, do this first)
Inventory: S/U-mode, Sv39, PLIC, CLINT, UART, boot memmap, DTB support.
Deliverable: `linux/PHASE0_INVENTORY.md` table with file:line evidence.

Decision gate:
- All present → Phase 1
- Missing Sv39 → pivot to QEMU co-verify (adding Sv39 is 2-6mo solo)
- Missing PLIC only → minimal PLIC (100-200 lines)
- Missing CLINT only → minimal CLINT (~50 lines)
- Missing UART only → minimal 16550 (~150 lines)
- Multiple missing → QEMU fallback + PHASE0_GAPS.md

### Phase 1 — OpenSBI banner (weeks 2-3)
### Phase 2 — Linux boot (weeks 3-5)
### Phase 3 — BusyBox shell (weeks 5-6)
### Phase 4 — Docs, CI, tag v2.1.0 (weeks 6-7)

## Fallback: QEMU Co-Verification
If Sv39 missing: QEMU riscv64-softmmu, compare_qemu.py mirroring compare_spike.py,
deliverable qemu/ dir + methodology update.

## What NOT to do
- No direct push to main; no editing formal/ or docs/HANDOFF.md
- No vendoring opensbi/linux/buildroot/qemu
- No regressing v1.4.0 results
- No force-push, no tag rewrite
- No SVA/assertions (formal chat's area)
- No "Linux boots" claim without shell-prompt log

## Key References
- docs/HANDOFF.md (formal's, full fix list)
- docs/VERIFICATION_METHODOLOGY.md
- src/ccore_types.bsv, test_soc/c64_c32/TbSoc.bsv
- scripts/pack_mem.py, compare_spike.py

## Working Rules
- Evidence-first (command output or file:line per claim)
- Propose commands, user runs and pastes
- Backup before editing verified files
- Small commits, tag milestones, never regress
- Update this file at end of each session
