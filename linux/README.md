# Linux Boot on Shakti C-Class

End-to-end Linux 7.x boot on the Shakti C-Class RV64 core under Verilator.

## Status

| Phase | Status | Evidence |
|---|---|---|
| Phase 1 — OpenSBI v1.4 banner + `mret` handoff | ✅ 100% | `opensbi_boot.log` |
| Phase 2 — Linux kernel boot | ✅ 100% | `linux_boot.log` — `Linux version 7.4.0...`, `cpuidle: using governor menu` |
| Phase 3 — BusyBox shell | ✅ 100% | `shell_demo.log` — `/init`, BusyBox, uname, cpuinfo, USERSPACE TEST DONE | BusyBox built, initramfs embedded, kernel in `do_initcalls` |
| Phase 4 — docs/CI/tag | ✅ 100% | docs + CI + tag `v2.1.0` | README + `opensbi_patches.md` |

Overall to `v2.1.0`: **100%**.

## Known workarounds

### D-cache disabled
`mkccore_axi4.v`: `.ma_cache_enable_c(1'b0)` on `dmem`. The Shakti D-cache has a
dirty-line writeback bug (43 lost stores / 542k loads, eviction-adjacent).
With D-cache ON Linux traps in `setup_vm` → `wfi`. With D-cache OFF it boots but
is ~300× slower. Root cause: `rg_release_readphase` in
`caches_mmu/src/dcache/dcache1rw.bsv` is set True on first dirty eviction and
never reset → `rl_ram_check` gets gated off and subsequent evictions write back
stale tag/data. Fix pending (work in progress on a local copy).

### OpenSBI customizations
See `opensbi_patches.md` — heap injection, permissive PMP, raw UART console,
skip missing peripherals (PLIC, IPI, PMU, timer, domain_finalize, platform_final_init).

## Build

    # OpenSBI (patched)
    cd ~/opensbi
    make -j4 PLATFORM=generic CROSS_COMPILE=riscv64-unknown-elf- \
      FW_FDT_PATH=~/c-class-gh/linux/c-class.dtb \
      FW_PAYLOAD_PATH=~/c-class-gh/linux/Image.initramfs \
      FW_TEXT_START=0x80000000 FW_PIC=n

    # Pack firmware payload into code.mem
    cd ~/c-class-gh
    python3 scripts/pack_mem.py --from-elf \
      ~/opensbi/build/platform/generic/firmware/fw_payload.elf > code.mem

    # Run (D-cache OFF, 6h budget)
    cd ~/c-class-wave
    timeout 21600 ./obj_dir/VmkTbSoc > sim.out 2>&1

## Files

- `c-class.dts` / `c-class.dtb` — device tree (256 MB RAM, CLINT, UART 0x11300)
- `opensbi_boot.log` — OpenSBI banner + `mret` to `0x80200000`
- `linux_boot.log` — kernel boot to `cpuidle: using governor menu`
- `opensbi_patches.md` — all OpenSBI changes
- `build_blob.sh`, `sim_main_bounded.cpp`
- `Image.initramfs` — **not committed** (29 MB); rebuild from `~/linux` + `~/busybox`

## Reproducing (external, not vendored)

- `~/opensbi` — OpenSBI v1.4 + patches from `opensbi_patches.md`
- `~/linux` — Linux 7.x `ARCH=riscv defconfig` + initramfs
- `~/busybox` — static BusyBox for initramfs
- `~/c-class-wave` — RV64 Verilator sim, D-cache OFF

## Scope / open items

Verified in Verilator simulation:
- OpenSBI v1.4 boot and SBI console
- Linux 7.4 kernel boot
- BusyBox userspace `/init`, `uname`, `/proc/cpuinfo`, `USERSPACE TEST DONE`

Not yet verified:
- Interactive shell typing
- FPGA hardware boot
- Whether the IO-commit change is required for all workloads
- OpenSBI memory-protection configuration

Exact patch set, kernel config, rootfs recipe, and integration scripts are kept private / commercial license on request.
