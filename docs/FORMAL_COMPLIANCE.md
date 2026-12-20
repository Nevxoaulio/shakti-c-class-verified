# Formal ISA Compliance — Shakti C-Class

## Tool versions
- Yosys 0.52; SBY v0.72; Yices 2.8.0; Z3 4.13.3; Boolector 1.5.118
- riscv-formal HEAD `c992aa61fdfe0846c5ed90324c596202a1c69b76`

## Method (`formal/`)
- `formal/core/wrapper.sv`: instantiates `mkccore_axi4`, taps `commitlog[309:0]`,
  decodes LSB-aligned BSV union variants (`MEM` [208:0], `CSR` [146:0], `REG` [74:0]),
  shadow GPR file (2048-bit flat), 1-commit lookahead for branch/jump `rvfi_pc_wdata`,
  `CommitLogMem` → `rvfi_mem_addr/rmask/wmask/rdata/wdata` (ALIGNED_MEM), formal AXI4
  imem (burst, constant) + dmem (single-outstanding R/W, OKAY) slaves.
- Formal stubs: `bram_stub.sv` (`bram_1rw_rf` 1-cycle read const data),
  `mkregisterfile_stub.v` (1-cycle reset init), `mkbpu_stub.v` (sequential predict),
  `mkfpu_stub.v`, `mkcombo_mul_stub.v`, `mkrestoring_div_stub.v`.
- `formal/run.sh`: formal-only copy of `mkriscv.v` with `rg_reset_cycle` starting 511
  (skips 512-cycle internal reset; original untouched).
- Scope: RV64I non-trapping execution only (`rvfi_trap=0`; branch/jump targets assumed
  4-byte aligned; loads/stores assumed naturally aligned per `RISCV_FORMAL_ALIGNED_MEM`;
  imem words forced to 32-bit opcode bits to exclude compressed instructions).
- A/F/D: verified by differential testing vs Spike (see `docs/VERIFICATION_METHODOLOGY.md`).

## Proof status — RV64I (BMC, Yices, `formal-verify`)
- **ALU 30/30 PASS** at depth 17 (current wrapper): add, addi, addiw, addw, and, andi,
  auipc, lui, or, ori, sll, slli, slliw, sllw, slt, slti, sltiu, sltu, sra, srai,
  sraiw, sraw, srl, srli, srliw, srlw, sub, subw, xor, xori.
- **Branches/jumps:** `insn_beq_ch0` PASS at depth 25 (latest wrapper).
  Remaining: `bne, blt, bge, bltu, bgeu, jal, jalr` (depth reduced to 20/35 for speed).
- **Loads/stores:** 11 checks (`lb,lbu,lh,lhu,lw,lwu,ld,sb,sh,sw,sd`) pending,
  depth 28 (AXI dmem slave in wrapper).
- M extension, C extension, CSR/Zicsr checks: pending wrapper/config work.
