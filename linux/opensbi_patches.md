# OpenSBI v1.4 patches for Shakti C-Class

All applied to ~/opensbi/lib/sbi/ or ~/opensbi/firmware/. All uncommitted
(upstream OpenSBI doesn't support C-Class uart_v2 / heap layout).

| File | Change | Reason |
|------|--------|--------|
| sbi_scratch.c | reset extra_offset if 0 before allocating | extra_offset was 0 at runtime -> ENOMEM in domain_init |
| sbi_heap.c | inject fw_start, fw_rw_offset, fw_heap_offset, fw_heap_size when zero | boot leaves heap fields unset |
| sbi_init.c | skip sbi_pmu_init, sbi_domain_finalize, sbi_platform_final_init, sbi_irqchip_init, sbi_ipi_init, sbi_timer_init; keep sbi_ecall_init | boot hangs / traps without these peripherals (no PLIC, no full domain setup) |
| sbi_hart.c | sbi_hart_pmp_configure -> permissive NAPOT (pmpaddr0=~0, pmpcfg0=0x1F); set mcounteren=0x7 | default PMP granularity rejects our memory regions |
| sbi_console.c | sbi_putc raw write to UART 0x11304; sbi_console_init sets raw console device | stock 16550 probe hangs on C-Class uart_v2 |
| firmware/fw_base.ldS | strip .dynsym / .rela.dyn SIZEOF references | bare-metal ld.bfd doesn't know these sections |
| firmware/Makefile (top) | remove -Wl,--exclude-libs,ALL | ld.bfd doesn't accept this flag |

Firmware build command:
  make -j4 PLATFORM=generic CROSS_COMPILE=riscv64-unknown-elf- \
    FW_FDT_PATH=.../linux/c-class.dtb \
    FW_PAYLOAD_PATH=.../linux/Image.initramfs \
    FW_TEXT_START=0x80000000 FW_PIC=n
