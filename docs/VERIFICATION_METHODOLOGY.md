# Verification Methodology

## 1. Functional suite (baseline)

`rv64ui-p` tests from `riscv-tests`, compiled to ELF at `~/riscv-tests/isa/rv64ui-p-*`.
Load with `scripts/pack_mem.py --from-elf <elf>` → `code.mem` (64-bit words),
simulate with Icarus Verilog against `build/hw/verilog/*.v` (`+rtldump`).

**Result:** 54 / 55 PASS. `rv64ui-p-ma_data` is a documented, spec-legal
divergence — the DUT traps on misaligned accesses (RISC-V Unprivileged
Spec §2.6; no hardware split-access LSU), writing `tohost = 0x539`.

## 2. Tooling cross-validation: `pack_mem.py` vs SiFive `elf2hex`

`scripts/pack_mem.py` is this repo's canonical ELF → 64-bit-word hex
converter (used to populate `code.mem`).

It was cross-validated against SiFive's reference tool
`elf2hex` (github.com/sifive/elf2hex, v1.0.1): output is **byte-identical**
for `rv64ui-p-add`, e.g.:

    scripts/verify_pack_mem_against_elf2hex.sh
    # IDENTICAL: pack_mem.py == elf2hex (521 lines, 64-bit words)

`elf2hex` is an **external, optional** tool. It is **not vendored** into
this repository; the cross-check script is provided so downstream users can
reproduce the validation if they have `elf2hex` installed:

    git clone https://github.com/sifive/elf2hex ~/elf2hex
    cd ~/elf2hex && autoreconf -i && ./configure --target=riscv64-unknown-elf \
      && make
    # (no `make install` needed — point the script at ~/elf2hex/elf2hex)

If `elf2hex` is not installed, the cross-check script exits with status 3
(SKIP) — this is not a failure; `pack_mem.py` remains the supported path.

## 3. Differential trace verification: Spike (`riscv-isa-sim`) vs C-Class RTL

Reference model: Spike built locally at `~/riscv-isa-sim/build/spike`.

    spike --isa=rv64gc --log-commits <elf> > /tmp/<name>.spike.log

DUT trace: `rtl.dump` produced by `vvp +rtldump`. The C-Class harness's
`mkTbSoc.v` includes a `TOHOST_HALT` patch (see §4) so simulation stops
one cycle after the first store to `tohost` (0x80001000).

Comparison: `scripts/compare_spike.py` parses both logs into per-commit
events (PC, register write, memory write), aligns on the first common PC
in `[min_pc, ∞)` (default `0x80000000`, skipping the RTL's 0x1000 boot
ROM), and requires exact match of every commit up to the `tohost` write.

Single test:

    ~/riscv-isa-sim/build/spike --isa=rv64gc --log-commits \
        ~/riscv-tests/isa/rv64ui-p-add > /tmp/spike_add.log
    vvp /tmp/sim +rtldump >/dev/null
    python3 scripts/compare_spike.py /tmp/spike_add.log rtl.dump --stop-at-tohost

Full suite:

    bash scripts/run_diff_verify.sh

## 4. Halt-on-tohost logic (implemented in BSV source)

The halt condition lives in `test_soc/c64_c32/TbSoc.bsv` inside the
`write_dump_file` rule (under `` `ifdef rtldump ``). It sets a one-cycle
`rg_tohost_halt` flag when a committed `Store` of size 2 or 3 writes value
`1` to either `0x80001000` or `0x80002000`; the rule then calls
`$display("TOHOST_HALT")` and `$finish(0)` on the next cycle, after the
store's trace line is written.

Because the check is in BSV source, it survives `make generate_verilog`.
The earlier manual `mkTbSoc.v` Verilog patch (v1.2.x / v1.3.0) and
`scripts/tohost_halt.patch` are no longer needed; the patch file was
removed in v1.4.0 (still reachable at
`git show v1.3.0:scripts/tohost_halt.patch` if anyone needs the historical
workaround).

`scripts/run_diff_verify.sh` still resolves each test's `tohost` symbol
from the ELF (for the comparator's `--tohost-addr` trace truncation),
while the BSV halt covers both standard (`0x80001000`) and `ld_st` /
`ma_data` (`0x80002000`) addresses directly.

## 5. Known exclusion from the differential run

Only `rv64ui-p-ma_data` is excluded (`run_diff_verify.sh` skips it).

`ma_data` tests misaligned load/store support. Both the DUT and Spike
(default config, no `--misaligned`) trap misaligned accesses — legal per
RISC-V Unprivileged Spec §2.6 — and both fail at test 668, writing the
same `tohost = 0x539` to `0x80002000`. This is not a DUT-vs-Spike
divergence; it is a test that expects hardware misaligned-access support
that neither model implements by default. See §1 for the functional
result context.

`rv64ui-p-ld_st` was previously excluded because its `tohost` lives at
`0x80002000`. As of v1.3.0 this is handled: `run_diff_verify.sh` derives
the tohost address per test from the ELF symbol table and passes it to
both the RTL (`+tohost_addr=`) and the comparator (`--tohost-addr`).
`ld_st` matches Spike 1454/1454 commits.

## 6. Reproduce

    # functional suite: see suite_results.txt / run_sim.sh
    # differential suite (53 PASS, 2 SKIP)
    bash scripts/run_diff_verify.sh
    # tooling cross-check
    ./scripts/verify_pack_mem_against_elf2hex.sh
