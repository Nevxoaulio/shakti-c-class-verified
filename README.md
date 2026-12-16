<div class="title-block" style="text-align: center;" align="center">

[![License](https://img.shields.io/badge/License-BSD%203--Clause-blue.svg)](LICENSE.iitm)
[![Verified Build](https://github.com/Nevxoaulio/shakti-c-class-verified/actions/workflows/verify.yml/badge.svg)](https://github.com/Nevxoaulio/shakti-c-class-verified/actions/workflows/verify.yml)
# C-Class Core Generator — Verified BSC 2026.01 Build
</div>

---

## Verified Build & Boot Trace (BSC 2026.01 + Icarus Verilog)

This fork adds the fixes required to build and boot the Shakti **C-Class** RISC-V core cleanly on modern Ubuntu 24.04 with Bluespec `bsc 2026.01` and Icarus Verilog.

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

### Quick Start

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

### 10 Gotchas Fixed in This Fork

1. **Reset >= 512 cycles** (`reset_cycles=512` in `makefile.inc`). A 10-cycle reset leaves the core dead (`inst_count=0`).
2. **`code.mem` must be 64-bit packed** (16 hex digits/line = 2 instructions) for `BRAM2BELoad` (`DATA_WIDTH=64`). Use `scripts/pack_mem.py`.
3. **RV64 `lui` sign-extends**: use `lui; slli 32; srli 32; jr` to jump to `0x80000000`.
4. **`boot.LSB` / `boot.MSB` are interleaved by address parity** (even addresses in LSB, odd in MSB; 8193 lines each including `@00000000`). Use `scripts/gen_boot.sh`.
5. **`rtl.dump` requires `vvp sim +rtldump`**.
6. **Do not pass `-B`** to `make generate_verilog` (tries to rebuild `/opt/bsc-.../lib/Libraries/*.bo`).
7. **`BRAM1Load.v` recovered from git blob `ee7d806`** (`src/common_verilog/BRAM1Load.v`) and included in `common_verilog/` + `build/hw/verilog/`.
8. **Only include one copy of `bram_1rw_rf.v`** (use `common_verilog/`, not `bsvwrappers/common_lib/`).
9. **BSV ~450 warnings are normal** (`S0089`, `G0010`, `G0020`, etc.); check `^Error:|BSC COMPILE ERROR` for real failures.
10. **Verilator needs `--no-timing`** and `-Wno-PINCONNECTEMPTY -Wno-DECLFILENAME -Wno-MODDUP -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND`.

### Status

- BSV rebuild: exit 0, 91 `.v` files
- iverilog elaboration: exit 0
- Boot chain: `0x1000 -> 0x80000000`, 15k+ trace lines
- `make test` unavailable (`verification/` not in this branch)
- rv64ui-p-add PASSED: wrote `0x0000000000000001` to `tohost` (`0x80001000`) in 17,823 trace lines (`code.mem` is the real compiled `rv64ui-p-add` ELF packed to 64-bit).

---

## Original Upstream Documentation

## What is C-Class

C-Class is a member of the [SHAKTI](https://shakti.org.in) family of processors.
It is an extremely configurable and commercial-grade 5-stage in-order core supporting the standard
RV64GCSUN ISA extensions. The core generator in this repository is capable of configuring the core
to generate a wide variety of design instances from the same high-level source code. The design instances
can serve domains ranging from embedded systems, motor-control, IoT, storage, industrial applications
all the way to low-cost high-performance linux based applications such as networking, gateways etc.

There have been multiple successful silicon [prototypes](http://shakti.org.in/tapeout.html)
of the different instances of the C-class thus proving its versatility. The extreme parameterization
of the design in conjunction with using an HLS like Bluespec, it makes it easy to add new features
and design points on a continual basis.

## Why Bluespec
The entire core is implemented in [Bluespec System Verilog (BSV)](https://github.com/BSVLang/Main),
an open-source high-level hardware description language. Apart from guaranteeing synthesizable
circuits, BSV also gives you a high-level abstraction, like going from assembly [level programming]
to C. You don’t do the dirty work, the compiler does all the work for you. It enables users to work
at a much higher level thereby increasing throughput.

The language is now supported by an open-source Bluespec compiler, which can generate synthesizable
verilog compatible for FPGA and ASIC targets.

## License
All of the source code available in this repository is under the BSD license.
Please refer to LICENSE.iitm for more details.

## Get Started [here](https://c-class.readthedocs.io/)

## Credits — Original SHAKTI C-Class Team (IIT Madras / CDAC)

Original upstream project: [gitlab.com/shaktiproject/cores/c-class](https://gitlab.com/shaktiproject/cores/c-class)

### Original Contributors (in alphabetical order of last name):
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

For any queries, please contact **shakti.iitm@gmail.com**
