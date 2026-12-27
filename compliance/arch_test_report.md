# RISC-V Architectural Compliance Testing — Shakti C-Class

## Result: **443/624 PASS** (70%)

**Environment:** ACT4 riscv-arch-test commit `507ed84`, GCC 14.2.0 cross,
Sail 0.17.1 reference model, Verilator 5.032 (--timing) simulation.

**Config:** RV64IMAFDCSU_Zicsr_Zifencei + Sv39, priv 1.10, 4 PMP entries (16-byte granule).

## Numbers

| Metric | Value |
|---|---|
| Total tests | **624** |
| PASS | **443** (70%) |
| FAIL | **181** |

## Fail categories (test suites)

```
     78 priv/PMP
     50 priv/Sv
     21 priv/Sm
     10 priv/Exceptions
      5 priv/S
      4 rv64i/I
      2 rv64i/Zihpm
      2 rv64i/Zalrsc
      2 priv/U
      2 priv/Svade
      2 priv/Sstvala
      2 priv/Interrupts
      1 priv/ZicsrF
```

## Fail reasons

```
     91 (tohost=3)
     90 (tohost=none)
```

## Known limitations (reflected in fails)

1. **PMP entries**: hardware has **4** usable PMP entries; UDB requires NUM_PMP_ENTRIES=16
   (UDB accepts only 0/16/64). Tests using pmp4-15 will fail.
2. **Priv spec 1.10 vs 1.12**: C-Class implements priv 1.10 (per rv64i_isa_checked.yaml);
   ACT env assumes 1.12+. Some CSR tests (menvcfg, mstatush, mconfigptr) fail or skip.
3. **Misaligned LDST**: C-Class traps (hw_data_misaligned_support=false); ACT tests
   expecting hardware handling fail.
4. **Interrupt delegation**: `*_INTR_IMPL=false` — interrupt tests were excluded from
   this run (deferred to Phase 2b).

## Reproduce

- ACT config: `compliance/act/`
- ACT commit: `507ed84` (riscv-arch-test, act4 branch)
- Full results: `compliance/act/results.txt` (624 lines)
- Runner: Verilator with `+rtldump` + signature comparison via `rtl.dump`
- Sim patches (in tree): mkTbSoc.v halt addr 0x80000010, $fflush(dump),
  mk_csrbox.v customcontrol=23, rvtest_setup.h mhpmevent-skip, mkicache.v $finish disable
