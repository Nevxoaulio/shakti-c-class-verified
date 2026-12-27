# BSP (Phase 5)

- start.S: stack setup, call main
- link.ld: SRAM at 0x80000000, 256 KB
- Boot flow: reset vector -> boot ROM -> load image -> jump to SRAM entry
- Memory map: see soc/ARCHITECTURE.md section 3
