# RV32IMAC ACT config (P4.4)

nexrv1-rv32imac.yaml is a derived config (from nexrv1-rv64gc.yaml); it
removes RV64-only extensions (Sv39, Sv48, Svade, Ssu64xl, Svbare, Zcd, Za128rs).
It is a starting point -- run needs a build of the C32IMACSU core
(test_soc/c64_c32/c32imacsu_deps.yaml) or the VEGA ET1031 core, neither of
which has been built in Phase 2 (which used the C-Class RV64GC fallback).

To run, once a RV32 core build exists:
    cd ~/act
    ./work/riscv_arch_tests/... (ACT flow) with --config compliance/act-rv32/nexrv1-rv32imac.yaml

Current baseline (for reference): v2.2.0 RV64GC 443/624 PASS
(docs/C_CLASS_DATASHEET.md).
