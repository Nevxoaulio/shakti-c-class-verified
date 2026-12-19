# Formal ISA Compliance — Shakti C-Class

## Tool versions
- Yosys 0.52
- SBY v0.72 (source install from YosysHQ/sby)
- Yices 2.8.0
- Z3 4.13.3
- Boolector 1.5.118
- riscv-formal HEAD `c992aa61fdfe0846c5ed90324c596202a1c69b76`
- Icarus Verilog / gcc toolchain as in `docs/HANDOFF.md`

## Method (`formal/`)
- `formal/core/wrapper.sv`: instantiates `mkccore_axi4`, taps `commitlog[309:0]`,
  decodes LSB-aligned BSV tagged-union variants (`MEM` [208:0], `CSR` [146:0],
  `REG` [74:0] with spfpu), drives RVFI. Shadow GPR file (2048-bit flat) tracks
  GPR writes from REG / MEM-load / CSR commits.
- Formal-only stubs (sound over-approximations for target ISA checks):
  `bram_stub.sv` (`bram_1rw_rf`: 1-cycle read, constant unconstrained data),
  `mkregisterfile_stub.v` (1-cycle reset init, functional 32x64 RF),
  `mkbpu_stub.v` (always sequential prediction),
  `mkfpu_stub.v` / `mkcombo_mul_stub.v` / `mkrestoring_div_stub.v` (unused by ALU checks).
- `formal/run.sh`: symlinks `build/hw/verilog/*.v` except BRAMs, swaps stubs,
  creates a formal-only copy of `mkriscv.v` with `rg_reset_cycle` starting at 511
  (skips 512-cycle internal reset wait; original file untouched).
- `formal/config/checks.cfg`: `isa rv64i`, `nret 1`, `solver yices`, `mode bmc`,
  `insn 17`, `cover 1 40`, `RISCV_FORMAL_ALIGNED_MEM`.

## Proof status (BMC)
| Check | Depth | Result | Time |
|---|---|---|---|
| cover (first `rvfi_valid`) | 26 (earlier config) | PASS | 46 s |
| `insn_add_ch0` | 17 | **PASS** | 3m41s |

Scope note: formal claim via riscv-formal covers **RV64IMC + Zicsr** in principle;
A/F/D are verified by differential testing against Spike (see `docs/VERIFICATION_METHODOLOGY.md`).
Traps are not in `commitlog` (stage5 drops trapping instructions before commit),
so trap/exception semantics are covered by functional + differential layers, not `rvfi_trap`.

## Known wrapper limitations before scaling
- `rvfi_pc_wdata = clog_pc + 4` is valid for ALU/upper-immediate instructions only.
  Branches (`beq/bne/blt/bge/bltu/bgeu`) and jumps (`jal/jalr`) need next-commit PC
  lookahead (or exposing commit PC sequence) to drive `rvfi_pc_wdata` correctly.
- `rvfi_mem_*` tied to 0 and dmem AXI channel is a dead slave (`d_arready=0`).
  Loads/stores need `CommitLogMem` decode into `rvfi_mem_addr/rmask/wmask/rdata/wdata`
  and a formal data-memory slave responding on d channel.
- `M` extension (`mul/div/rem/...`) needs real `mkcombo_mul` / `mkrestoring_div`
  (or ALTOPS) instead of stubs; `C` needs raw compressed instruction word in `rvfi_insn`
  and 2-byte PC increment handling.
