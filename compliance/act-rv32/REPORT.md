# ACT RV32IMAC -- Report (Phase 4)

## Config
- File: compliance/act-rv32/nexrv1-rv32imac.yaml
- Extensions: RV32IMAFCSU (per C32IMACSU reference core)
- Widths: MXLEN = SXLEN = UXLEN = 32
- ASID_WIDTH = 9 (MXLEN=32 constraint)
- Zcf added (RV32 F + C requirement)
- Derived from RV64GC baseline with 64-bit-only extensions removed
  (D, Sv39, Sv48, Svade, Svbare, Ssu64xl, Zcd)
- MUTABLE_MISA_D removed
- TRAP_ON_SFENCE_VMA_WHEN_SATP_MODE_IS_READ_ONLY set

## ELF generation (ACT DUT prep)
- 361 of 362 tests build through ACT's UDB prep + GCC + Sail flow
- 1 test (Exceptions_S-00) fails on a Sail 0.17.1 assertion during
  signature capture -- reference-model issue, not DUT or config

## DUT execution
- Sample test: rv32i/I/I-add-00.sig.elf
- DUT ran for 3,685,987 trace cycles on C32 RV32IMAC RTL
- Trace comparison vs Spike: 159 mismatches, concentrated at the
  S-mode trap setup / teardown sequence (0x80007010+)
- Root cause: same class of S-mode trap-handling differences documented
  in the RV64 baseline (181 fails / 10 priv/Exceptions at v2.2.0, see
  docs/V230_RTL_CHANGES.md)

## Known limitations
- Full ACT suite (361 tests) not yet executed end-to-end on DUT
- S-mode trap semantics need reconciliation for full ACT pass
- Trap-delegation parameters may need adjustment based on the RV64
  baseline remediation roadmap

## Evidence
- ELF generation log: compliance/act-rv32/evidence/act_generate5.log
- DUT trace:          generated as rtl.dump by ./obj_dir/VmkTbSoc_rv32 +rtldump (3.6M lines; not committed due to size); comparison summary in evidence/act_sample_compare_i.log
- Trace diff:         compliance/act-rv32/evidence/act_sample_compare_i.log
- Spike reference:    compliance/act-rv32/evidence/spike_act_rv32_i.log
- DUT halt:           test_soc/c64_c32/TbSoc.bsv -- halt includes
                      ACT tohost 0x80000010 as well as 0x80001000/0x80002000
