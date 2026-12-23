# Formal ISA Compliance — Shakti C-Class

*Generated on 2026-12-23 by `formal/farm/make_docs.py` from the proof results. Do not edit the tables by hand: re-run the script.*

## 1. Result

**77 of 93 checks are complete** (every planned commit cycle passed), **16 are partial** (every cycle that finished passed; the remaining cycles hit the solver time limit) and **0 have a counterexample**. 450 individual (check, cycle) proofs passed in total.

| group | checks | complete | partial | failed | planned commit cycles |
|---|---|---|---|---|---|
| RV64I integer ALU | 30 | 30 | 0 | 0 | 17–20 |
| RV64I loads/stores | 11 | 0 | 11 | 0 | 22–26 |
| RV64I branches and jumps | 8 | 8 | 0 | 0 | 19–26 |
| M extension (ALTOPS) | 13 | 8 | 5 | 0 | 18–23 |
| C integer / ALU | 18 | 18 | 0 | 0 | 17–20 |
| C loads/stores | 8 | 8 | 0 | 0 | 22–26 |
| C control flow | 5 | 5 | 0 | 0 | 19–26 |

Checks are bounded model checks with the riscv-formal `insn_*` models, run on the C-Class RTL in `build/hw/verilog/` (formal copy; the RTL itself is not modified). The sections below say exactly what this does and does not establish.

## 2. What is claimed

For each instruction in section 4, at each commit cycle listed, for **all executions from reset** inside the scope of section 5, the architectural effect the core reports in its commit log — destination register and value, memory address / byte mask / data, and next PC — equals the effect defined by the RISC-V specification (the riscv-formal `insn_*` model of that instruction), evaluated on the architectural register state rebuilt from the earlier commits. Registers x1–x31 start with arbitrary values (x0 is zero), so operand values are fully symbolic.

"Commit cycle N" means the checked instruction retires in clock cycle N after reset. Different cycles are different scenarios (first instruction, later instruction after dependencies, cache miss versus hit, taken versus not-taken branch). A cycle that is *unreachable* (no execution retires that instruction at that cycle under the stated scope) is reported as such, not as a pass.

This is **bounded** evidence. It is not an unbounded proof of the whole ISA (section 6).

## 3. Method

- **RVFI wrapper** (`formal/core/wrapper.sv`): instantiates `mkccore_axi4`, taps the 310-bit commit log (`CommitLogPacket`, layout in `formal/README.md`) and presents it as riscv-formal RVFI. Source register values come from a *shadow register file* rebuilt from all committed register writes (ALU/jump results, loads, atomics, CSR reads). For branches and jumps the next PC is taken from the *next* commit (one-commit look-ahead); for other instructions it is pc+4 (pc+2 for 16-bit instructions).
- **Symbolic initial registers**: x1–x31 hold arbitrary constants at reset; the same values initialise the core register file and the shadow register file.
- **Abstractions of the core** (formal copies only, in `formal/core/` and `formal/farm/build_core.sh`):
  - branch predictor: stub with sequential prediction; FPU: stub; register file: functional model of the BSV module;
  - `mkcombo_mul` / `mkrestoring_div`: ALTOPS stand-ins in the M-extension runs (see section 6); inert in the other runs;
  - block RAMs: tag arrays and D-cache data return arbitrary constants; I-cache data banks are real memories in the control-flow runs (`FORMAL_REAL_ICACHE_DATA`);
  - the 512-cycle internal reset counter is started at 511 (reset shortcut);
  - instruction memory: constant AXI4 ROM of 128 bytes (aliased over the address space); data memory: AXI4 slave returning constant data, always OKAY.
- **Solver**: Boolector through SymbiYosys (`smtbmc`), tools: Yosys 0.72+34; SymbiYosys v0.71-7-gb21f778; OSS CAD Suite 2026-12-20; riscv-formal commit `c992aa61fdfe0846c5ed90324c596202a1c69b76`. The parallel proof farm used for the full run is in `formal/ci/`; its scripts are in `formal/farm/`.
- **Configurations** (`formal/config/`): `cclass` (RV64I; `checks` = ALU and loads/stores, `checks_br` = branches/jumps with restricted instruction memory), `cclass_m` (M, ALTOPS), `cclass_c` (C extension, all-16-bit instruction memory; `checks_cj` = compressed control flow).

## 4. Results

| check | group | cycles passed | unreachable cycles | not completed | verdict |
|---|---|---|---|---|---|
| insn_add | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_addi | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_addiw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_addw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_and | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_andi | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_auipc | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_lui | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_or | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_ori | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sll | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_slli | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_slliw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sllw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_slt | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_slti | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sltiu | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sltu | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sra | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_srai | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sraiw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sraw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_srl | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_srli | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_srliw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_srlw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_sub | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_subw | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_xor | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_xori | RV64I integer ALU | 17–20 | – | – | COMPLETE |
| insn_lb | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_lbu | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_ld | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_lh | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_lhu | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_lw | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_lwu | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_sb | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_sd | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_sh | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_sw | RV64I loads/stores | 22–25 | – | 26 | **PARTIAL** |
| insn_beq | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_bge | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_bgeu | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_blt | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_bltu | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_bne | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_jal | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_jalr | RV64I branches and jumps | 19–26 | – | – | COMPLETE |
| insn_div | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_divu | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_divuw | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_divw | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_mul | M extension (ALTOPS) | 18–21 | – | 22–23 | **PARTIAL** |
| insn_mulh | M extension (ALTOPS) | 18–21 | – | 22–23 | **PARTIAL** |
| insn_mulhsu | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_mulhu | M extension (ALTOPS) | 18–21 | – | 22–23 | **PARTIAL** |
| insn_mulw | M extension (ALTOPS) | 18–22 | – | 23 | **PARTIAL** |
| insn_rem | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_remu | M extension (ALTOPS) | 18–22 | – | 23 | **PARTIAL** |
| insn_remuw | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_remw | M extension (ALTOPS) | 18–23 | – | – | COMPLETE |
| insn_c_add | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_addi | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_addi16sp | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_addi4spn | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_addiw | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_addw | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_and | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_andi | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_li | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_lui | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_mv | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_or | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_slli | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_srai | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_srli | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_sub | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_subw | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_xor | C integer / ALU | 17–20 | – | – | COMPLETE |
| insn_c_ld | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_ldsp | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_lw | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_lwsp | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_sd | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_sdsp | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_sw | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_swsp | C loads/stores | 22–26 | – | – | COMPLETE |
| insn_c_beqz | C control flow | 19–26 | – | – | COMPLETE |
| insn_c_bnez | C control flow | 19–26 | – | – | COMPLETE |
| insn_c_j | C control flow | 19–26 | – | – | COMPLETE |
| insn_c_jalr | C control flow | 19–26 | – | – | COMPLETE |
| insn_c_jr | C control flow | 19–26 | – | – | COMPLETE |

Checks that are not complete (cycle = commit cycle counted from reset):

- `insn_lb`: not completed at cycle(s) 26 (time limit)
- `insn_lbu`: not completed at cycle(s) 26 (time limit)
- `insn_ld`: not completed at cycle(s) 26 (time limit)
- `insn_lh`: not completed at cycle(s) 26 (time limit)
- `insn_lhu`: not completed at cycle(s) 26 (time limit)
- `insn_lw`: not completed at cycle(s) 26 (time limit)
- `insn_lwu`: not completed at cycle(s) 26 (time limit)
- `insn_sb`: not completed at cycle(s) 26 (time limit)
- `insn_sd`: not completed at cycle(s) 26 (time limit)
- `insn_sh`: not completed at cycle(s) 26 (time limit)
- `insn_sw`: not completed at cycle(s) 26 (time limit)
- `insn_mul`: not completed at cycle(s) 22–23 (time limit)
- `insn_mulh`: not completed at cycle(s) 22–23 (time limit)
- `insn_mulhu`: not completed at cycle(s) 22–23 (time limit)
- `insn_mulw`: not completed at cycle(s) 23 (time limit)
- `insn_remu`: not completed at cycle(s) 23 (time limit)

## 5. Scope (non-trapping execution)

- No traps or interrupts: the commit log does not report them, `rvfi_trap` is tied to 0, interrupt and debug inputs are tied off.
- Loads/stores are naturally aligned (`RISCV_FORMAL_ALIGNED_MEM`); branch/jump targets are aligned (4 bytes, 2 bytes with C); `jalr` / `c.jr` / `c.jalr` targets lie in the 4 KB RAM window at `0x80000000`.
- Branch/jump runs restrict instruction memory to words that cannot trap (`nop`, branches, `jal`, `jalr`; for C: `c.nop`, `c.j`, `c.beqz`, `c.bnez`, `c.jr`, `c.jalr`).
- RV64 only (XLEN = 64), machine mode, no virtual memory.

## 6. What is NOT claimed

- **Not an unbounded proof.** Only the commit cycles listed in section 4 were checked. Behaviour at other cycles, deeper pipeline states and long executions is not covered.
- **M extension arithmetic.** The M runs use ALTOPS: the multiplier/divider is replaced by a stand-in operation. They check operand selection, signedness, word-operation handling, result selection and write-back — **not** the correctness of the multiplication/division arithmetic itself.
- **A, F, D extensions, Zicsr/CSR semantics, privileged architecture, traps, MMU/PMP, caches as such:** not formally covered here (atomics appear only as context instructions; the FPU is a stub). The base-integer functional (`rv64ui-p`) and Spike differential layers described in `docs/VERIFICATION_METHODOLOGY.md` cover RV64I only; wider ISA coverage (A/F/D/C/M, privileged) is reported separately in the architecture-compliance/benchmark results. None of that replaces formal proofs for the items listed here.
- **riscv-formal consistency checks** (`reg`, `pc_fwd`, `pc_bwd`, `causal`, `unique`, `liveness`, …) were not run: the RVFI stream is reconstructed from the commit log, so they would hold by construction and say nothing about the core.
- **Abstracted blocks** (branch predictor, FPU, cache arrays) are not verified by these runs.
- Results depend on the stated tool versions; the final runs used a single solver (Boolector).

## 7. Validation of the setup

- **Mutation test**: a data-dependent bug is injected into the formal copy of the adder (bit 0 of the sum flips when bit 40 of both operands is set). The `add` check on that core must fail. Result: FAIL, as required (the injected bug was detected). This is what shows the checks can detect a bug that zero or small operands would never expose.
- **Symbolic operands reach the core**: during bring-up a cover run showed that the first retired instruction (cycle 17) can read two non-zero source registers.
- **Setup defects found and fixed while validating**: (a) an earlier environment started all registers at zero, so first-instruction proofs only exercised zero operands — replaced by symbolic registers; (b) the shadow register file ignored results of atomic instructions, producing false failures when an atomic preceded the checked instruction — fixed; (c) register-index errors in an intermediate shadow-register edit were caught by the same runs. No counterexample remains that is attributed to the core.
- Earlier single-cycle runs with Yices agreed with the Boolector results.

## 8. Reproduce

Single check on a local machine (about 5 minutes for ALU checks at cycle 17):

    source ~/oss-cad-suite/environment          # yosys, sby, boolector (OSS CAD Suite 2026-12-20)
    formal/run.sh cclass checks add 17           # <core> <checks dir> <insn> <commit cycle>

Everything in parallel on CI: see `formal/ci/README.md` and `formal/farm/queue.txt`.
