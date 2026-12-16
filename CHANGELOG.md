# Changelog

## [1.0.0] — Verified BSC 2026.01 Build (54/55 rv64ui-p PASS)

### Verified
- BSV clean rebuild: exit 0, 92 Verilog `.v` files generated
- Icarus Verilog elaboration: exit 0
- Boot chain: `0x1000` -> `0x80000000`
- `rv64ui-p` suite: **54 / 55 PASS**
  - `rv64ui-p-add` PASS (`tohost @ 0x80001000 = 1`)
  - `rv64ui-p-fence` PASS (`tohost @ 0x80001000 = 1`)
  - `rv64ui-p-fence_i` PASS (`tohost @ 0x80001000 = 1`)
  - `rv64ui-p-ld_st` PASS (`tohost @ 0x80002000 = 1`)
- GitHub Actions CI (`verify.yml`, SHA-256 compatible): green

### Fixed
- `src/decoder.bsv`: removed `Fence` from `microtrap`; forced `rd=0`/`rs1=0`/`imm=0` for FENCE/FENCE.I
- `src/stage3.bsv`: bypassed misaligned trap for Fence/FenceI
- `caches_mmu/src/dcache/dcache1rw.bsv`: fence writeback wait (`rg_fence_pending`) + tag/data re-prefetch
- Recovered `BRAM1Load.v` from blob `ee7d806`
- 64-bit packed `code.mem`, interleaved `boot.LSB`/`boot.MSB`, 1000-cycle reset in `tb_top.v`

### Known Limitation
- `rv64ui-p-ma_data` (`tohost = 0x539`): traps misaligned loads/stores per RISC-V Unprivileged Spec §2.6.
