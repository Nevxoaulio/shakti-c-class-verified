# RV32IMAC ACT configuration (v3.0.0)

- Config: compliance/act-rv32/nexrv1-rv32imac.yaml (RV32IMAFCSU; MXLEN/SXLEN/UXLEN=32; ASID_WIDTH=9; Zcf added; D/Sv removed).
- Sail config: compliance/act-rv32/sail.json (xlen=32).
- ACT ELF generation: 361 of 362 ELFs generated; Exceptions_S-00 is blocked by a Sail 0.17.1 assertion.
- Sample RV32I ELF simulated on C32 RV32IMAC RTL; trace comparison logged; 159 S-mode trap mismatches documented.
- Full-suite pass is not claimed. See compliance/act-rv32/REPORT.md and evidence/act_sample_compare_i.log.
- C32 build recipe: soc/scripts/build_c32_rv32.sh.
- Test config: compliance/act-rv32/test_config.yaml.
