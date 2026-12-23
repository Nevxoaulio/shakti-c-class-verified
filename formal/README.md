# Formal Verification — Shakti C-Class

Formal ISA compliance using [YosysHQ/riscv-formal](https://github.com/YosysHQ/riscv-formal).

## Scope (v2.0.0)

- Formal claim: **RV64IMC + Zicsr** via riscv-formal.
- A / F / D extensions: not formally modelled upstream; verified via
  differential testing against Spike (see `docs/VERIFICATION_METHODOLOGY.md`).
- Traps / exceptions: `commitlog` does not carry a trap signal (trapping
  instructions are dropped before commit in stage5). Formal claim covers
  non-trapping instruction correctness only; trap semantics are covered by
  the functional suite + differential tests.

## Prerequisites

    sudo apt install yosys z3 boolector
    git clone https://github.com/YosysHQ/sby && cd sby && sudo make install
    git clone https://github.com/YosysHQ/riscv-formal ~/riscv-formal

Verify: `yosys -V`, `z3 --version`, `sby --version`, `yosys-smtbmc`.

## Reproduce

    cd ~/c-class-gh
    ./formal/run.sh insn_add_ch0      # single check
    ./formal/run.sh gen               # generate checks only, don't run sby
    ./formal/run.sh all               # run everything

## Layout

    formal/core/wrapper.sv      RVFI wrapper (instantiates mkccore_axi4,
                                decodes commitlog[309:0], shadow RF)
    formal/config/checks.cfg    riscv-formal genchecks config
    formal/run.sh               setup + genchecks + sby

## Commitlog layout (confirmed from mkTbSoc.v write_dump_file)

    [309]      valid
    [308:307]  mode  (Privilege_mode: 0=U, 1=S, 3=M)
    [306:243]  pc
    [242:211]  instruction
    [210:209]  inst_type tag (0=None, 1=MEM, 2=CSR, 3=REG)

    MEM  [208:145] addr, [144:81] data, [80:17] commit_data,
         [16:14] access, [13:9] rd, [8] irf, [7:5] size, [4:0] atomic_op
    CSR  [208:197] csr_addr, [196:133] wdata, [132:128] rd,
         [127:64] rdata, [63:62] op
    REG  [208:145] wdata, [144:140] rd, [139] irf

## Notes

- `mkccore_axi4.v` is instantiated directly. Verilog sources come from
  `build/hw/verilog/*.v` via `hw/` symlink created by `run.sh`.
- Shadow register file tracks GPR writes from commitlog (REG / MEM-load / CSR
  variants) so `rvfi_rs1_rdata`/`rvfi_rs2_rdata` reflect pre-state.
- `rvfi_pc_wdata = pc_rdata + 4` is valid for `isa rv64i` only. When adding
  C extension, revisit (need 1-cycle lookahead or PC-tracking).
- `rvfi_trap` is tied to 0 (commitlog has no trap signal).
- Depth 50 is a starting guess — regfile init is 32 cycles in BSV, so first
  commit is ~cycle 37. Tune depth if sby reports UNSAT-without-cover or SAT.
