# Phase 0 — C-Class Linux Boot Feasibility Inventory

Base: v1.4.0 (main @ c6ed817), branch `linux-boot`
Date: 2026-12-18
Method: `grep -rniE` over `src/`, `test_soc/`, `caches_mmu/`, `devices/`,
`build/hw/verilog/`. `rg` is not installed on this machine.

## Summary

| Feature | Present | Evidence | Gap | Decision |
|---|---|---|---|---|
| M / S / U-mode | Yes | ccore_types.bsv:47-49, 305, 361, 752-758; decoder.bsv:101-106 | None | Proceed |
| S-mode CSRs (medeleg/mideleg/satp/sret/stvec/sepc/scause) | Yes | ccore_types.bsv:287, 309-310; decoder.bsv:124, 129, 532, 685; stage5.bsv:329; ccore.bsv:502-506 | None | Proceed |
| Sv39 MMU (PTW + TLB) | Yes | ptwalk_rv64.bsv:64, 125-128, 130, 154-156; ptwalk_merged.bsv:81, 240; ccore.bsv:139 | None | Proceed |
| PMP | Yes | caches_mmu/src/pmp/pmp_func.bsv; ccore.bsv:146-157 | None | Proceed |
| CLINT (mtime/mtimecmp/msip) | Yes | Soc.bsv:122, 200-201, 214-219; Soc.defines:35-36; devices/clint/ | None | Proceed |
| PLIC | Not wired in c64_c32 | Soc.bsv:204-211 (sb_plic_meip(0)/sb_plic_seip(0) constants); devices/plic/ + devices/riscv-plic/ present; nexys_video/Soc.defines:141-142 (PLIC at 0x0C00_0000) | Medium (non-blocker) | Defer — boot with CLINT timer only; wire a PLIC in Phase 3 if userspace needs external IRQs |
| UART | Custom (not 16550) | devices/uart_v2/uart.defines:8-46 (BaudReg 0x0, TxReg 0x4, RxReg 0x8, StatusReg 0xc, ...); Soc.bsv:121 (mkuart_axi4); Soc.defines:33-34 (base 0x11300, end 0x11340) | Medium | Write minimal OpenSBI driver for uart_v2 + Linux earlycon; do NOT add 16550 IP |
| Boot memmap | reset PC = 0x8000_0000; RAM 0x8000_0000–0x8FFF_FFFF (256 MB); bootrom 0x1000–0x10FFF | Soc.defines:29-32; ccore.bsv:130 (resetpc arg); Soc.bsv:124-126 | Minor: confirm BRAM depth via Addr_space | Proceed |
| DTB | Exists, needs updates | boot/c-class.dts: memory size 2 GB (actual 256 MB), no UART node, no PLIC node; boot/Makefile (dtc + xxd embedding) | Low | Update DTS in Phase 1: fix memory size, add UART node |

## Decision gate

From the milestone plan:

- All present → Phase 1
- Missing Sv39 → QEMU co-verify (2–6 months to add solo)
- Missing PLIC only → minimal PLIC (~100–200 lines), then Phase 1
- Missing CLINT only → minimal CLINT (~50 lines), then Phase 1
- Missing UART only → minimal 16550 (~150 lines), then Phase 1
- Multiple missing → QEMU fallback

**Verdict: Proceed to Phase 1.**

- Sv39 → confirmed present. No QEMU pivot needed.
- M/S/U + S-mode CSRs → confirmed present. Linux runs natively.
- CLINT → confirmed present. Scheduler tick available.
- PLIC → missing in c64_c32 SoC, but not a boot blocker. Linux boots with
  CLINT timer only. IP exists (devices/plic, devices/riscv-plic); wiring
  can be deferred.
- UART → present, but custom register layout. Needs a small OpenSBI driver
  and Linux earlycon. No new IP needed.

## Detailed evidence

### Privilege modes
- `src/ccore_types.bsv:47-49` — Ecall_from_machine / Ecall_from_user / Ecall_from_supervisor
- `src/ccore_types.bsv:305, 361` — `Privilege_mode prv`, `Privilege_mode mode`
- `src/ccore_types.bsv:752-758` — ifdef user / supervisor / machine bitfields
- `src/decoder.bsv:101-106` — m_enabled / s_enabled / u_enabled gates

### S-mode CSRs
- `src/ccore_types.bsv:287` — csr_mideleg
- `src/ccore_types.bsv:309-310` — csr_mstatus, csr_sstatus
- `src/decoder.bsv:124, 129` — medeleg / mideleg in trap dispatch
- `src/decoder.bsv:532` — MRET decode
- `src/decoder.bsv:685` — SRET decode
- `src/stage5.bsv:329` — URET / SRET / MRET execution
- `src/ccore.bsv:502-506` — satp / mstatus wired into PTW and dmem

### Sv39 MMU
- `caches_mmu/src/tlbs/ptwalk_rv64.bsv:64` — satp_mode = wr_satp[63:60]
- `ptwalk_rv64.bsv:125-128` — VPN[2], VPN[1], VPN[0] each 9 bits (bits 38:30, 29:21, 20:12) — Sv39 exactly
- `ptwalk_rv64.bsv:130` — max_levels = satp_mode == 8 ? 2 : 3 (satp_mode=8 is Sv39 in RV64)
- `ptwalk_rv64.bsv:154-156` — PPN[0..2] each 9 bits
- `caches_mmu/src/tlbs/ptwalk_merged.bsv:81` — comment: "1-sv32  2-sv39  3-sv48"
- `ptwalk_merged.bsv:240` — ifdef sv39 branch
- `src/ccore.bsv:139` — mkptwalk instantiation

### TLB + PTW state machine
- `caches_mmu/src/tlbs/` contains fa_itlb.bsv, fa_dtlb.bsv, ptwalk_rv64.bsv,
  ptwalk_merged.bsv, ptwalk_hypervisor.bsv, ptwalk_rv32.bsv
- `src/ccore.bsv:522-548` — 4 rules (itlb_req, ptwalk_resp_itlb, dtlb_req,
  ptwalk_resp_dtlb) implement the PTW state machine

### CLINT
- `test_soc/c64_c32/Soc.bsv:122` — mkclint_axi4 instantiation
- `Soc.bsv:200-201` — sb_clint_mtip, sb_clint_mtime wired to each core
- `Soc.bsv:214-219` — sb_clint_msip wired to each core
- `Soc.defines:35-36` — ClintBase = 0x0200_0000, ClintEnd = 0x020B_FFFF
- `devices/clint/` — IP present

### PLIC (not wired in c64_c32)
- `test_soc/c64_c32/Soc.bsv:204-211` — ccore[i].sb_plic_meip(0) and
  sb_plic_seip(0) — constant zero, no PLIC connected
- `devices/plic/` and `devices/riscv-plic/` — IP present, usable
- `test_soc/nexys_video/Soc.defines:141-142` — PLIC at 0x0C00_0000 in
  nexys_video SoC
- Decision: defer. Linux kernel boots to shell with only the CLINT timer.
  Userspace without external IRQs is fine for a "Linux boots" demo.

### UART (custom, not 16550)
- `devices/uart_v2/uart.defines:8-46`:
  - BaudReg      0x0
  - TxReg        0x4
  - RxReg        0x8
  - StatusReg    0xc
  - DelayReg     0x10
  - ControlReg   0x14
  - InterruptEn  0x18
  - IQ_cycles    0x1C
  - RX_Threshold 0x20
  - FIFO_Count   0x28
- `test_soc/c64_c32/Soc.bsv:121` — mkuart_axi4(curr_clk, curr_reset, 5, 0, 0)
- `Soc.defines:33-34` — UartBase = 0x11300, UartEnd = 0x11340
- `devices/uart_v2/uart_driver.c:4, 19, 36` — asm driver hardcodes base 0x11300
- Not NS16550-compatible: 16550 has THR at 0x0, LSR at 0x5, etc. Different layout.
- Decision: small OpenSBI UART driver (override sbi_console_putchar or add
  lib/utils/uart/uart_v2.c) + Linux earlycon for the demo.

### Boot memory map
- `Soc.defines:29-32`:
  - MemoryBase  0x8000_0000
  - MemoryEnd   0x8FFF_FFFF (256 MB)
  - BootRomBase 0x0000_1000
  - BootRomEnd  0x0001_0FFF
- `Soc.bsv:124-125` — mkbram_axi4(MemoryBase, "code.mem", "MainMEM") — main RAM
- `Soc.bsv:126` — mkbootrom_axi4(BootRomBase) — boot ROM
- Reset PC: resetpc parameter to mkccore_axi4 (ccore.bsv:130); source in
  TbSoc.bsv (verified in step 2 grep below)

### DTB
- `boot/c-class.dts` exists (Chromite platform, IITM origin)
- `boot/c-class.dtb`, `boot/config.c-class`, `boot/boot.hex` generated by
  boot/Makefile (dtc + xxd)
- Issues to fix in Phase 1:
  - memory node reg = <0x0 0x80000000 0x0 0x80000000> → 2 GB declared,
    actual 256 MB. Change to <0x0 0x80000000 0x0 0x10000000>
  - no UART node → add serial@11300 with custom compatible
  - no PLIC node → add if/when PLIC is wired
  - no chosen/stdout-path → add so kernel picks console

## Next step

Phase 1 — OpenSBI banner:

1. Clone OpenSBI to ~/opensbi (external, not vendored)
2. Add minimal UART driver for uart_v2 (TxReg at base+0x4)
3. Update boot/c-class.dts → linux/c-class.dts (fix memory size, add UART node)
4. Build OpenSBI with the custom UART, PLATFORM=generic
5. Convert firmware ELF to code.mem format; load at 0x8000_0000; boot the core
6. Capture the OpenSBI banner from UART output → linux/opensbi_boot.log
