# Shakti C-Class RISC-V — Verified BSC 2026.01 Build

Verified build of the **Shakti C-Class** RISC-V core from Bluespec BSV sources for **BSC 2026.01 + Icarus Verilog** on Ubuntu 24.04.

## Verified Boot Trace

~~~text
core 0: 3 0x0000000000001000 (0x800002b7) x5 0xffffffff80000000   # lui  t0, 0x80000 (RV64 sign-ext)
core 0: 3 0x0000000000001004 (0x02029293) x5 0x8000000000000000   # slli t0, 32
core 0: 3 0x0000000000001008 (0x0202d293) x5 0x0000000080000000   # srli t0, 32
core 0: 3 0x000000000000100c (0x00028067)                          # jr   t0
core 0: 3 0x0000000080000000 (0x00000013)                          # nop  (code.mem entry)
core 0: 3 0x0000000080000004 (0x00000013)                          # nop
core 0: 3 0x0000000080000008 (0x00000013)                          # nop
core 0: 3 0x000000008000000c (0x00000013)                          # nop
core 0: 3 0x0000000080000010 (0xffdff06f)                          # jal  x0, -4
core 0: 3 0x000000008000000c (0x00000013)                          # loops
~~~

## Quick Start

~~~bash
# 1. Build Verilog from BSV (~4 min cold)
make clean
rm -rf build/hw/intermediate/* build/hw/verilog/* obj_dir
find . -type f \( -name '*.bo' -o -name '*.ba' -o -name '*.bi' \) -delete
make generate_verilog 2>&1 | tee gen_verilog.log

# 2. Generate bootloader halves
./scripts/gen_boot.sh

# 3. Compile + simulate
./scripts/run_sim.sh
~~~

## 10 Gotchas Fixed in This Fork

1. **Reset >= 512 cycles** (`reset_cycles=512` in `makefile.inc`). 10 cycles leaves core dead.
2. **`code.mem` must be 64-bit packed** (16 hex digits/line = 2 instructions) for `BRAM2BELoad` (`DATA_WIDTH=64`). Use `scripts/pack_mem.py`.
3. **RV64 `lui` sign-extends**: use `lui; slli 32; srli 32; jr` to jump to `0x80000000`.
4. **`boot.LSB` / `boot.MSB` are interleaved by address parity** (even in LSB, odd in MSB; 8192 lines each). Use `scripts/gen_boot.sh`.
5. **`rtl.dump` requires `vvp sim +rtldump`**.
6. **Do not pass `-B`** to `make generate_verilog` (tries to rebuild `/opt/bsc-.../lib/Libraries/*.bo`).
7. **`BRAM1Load.v` recovered from git blob `ee7d806`** (`src/common_verilog/BRAM1Load.v`) and included in `common_verilog/` + `build/hw/verilog/`.
8. **Only include one copy of `bram_1rw_rf.v`** (use `common_verilog/`, not `bsvwrappers/common_lib/`).
9. **BSV ~450 warnings are normal** (`S0089`, `G0010`, `G0020`, etc.); check `^Error:|BSC COMPILE ERROR` for real failures.
10. **Verilator needs `--no-timing`** and `-Wno-PINCONNECTEMPTY -Wno-DECLFILENAME -Wno-MODDUP -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND`.

## Status

- BSV rebuild: exit 0, 91 `.v` files
- iverilog elaboration: exit 0
- Boot chain: `0x1000 -> 0x80000000`, 15k+ trace lines
- `make test` unavailable (`verification/` not in branch)
- `code.mem` is a 5-instruction stub; real `rv64ui-p-add` requires riscv-tests + toolchain
