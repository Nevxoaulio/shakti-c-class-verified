# Changelog

## [1.0.0] — Verified BSC 2026.01 Build

### Added
- `tb_top.v`: 100 MHz clock testbench with 1000-cycle active-low reset
- `scripts/gen_boot.sh`: generates interleaved `boot.LSB` / `boot.MSB`
- `scripts/pack_mem.py`: converts 32-bit hex/ELF to 64-bit packed `code.mem`
- `scripts/run_sim.sh`: one-command elaboration + simulation + trace print
- `common_verilog/BRAM1Load.v` and `build/hw/verilog/BRAM1Load.v`: recovered from git blob `ee7d806` (`src/common_verilog/BRAM1Load.v`)
- `.github/workflows/verify.yml`: SHA-256 compatible CI verifying boot trace
- `shakti_verilog.zip` release bundle

### Fixed
- BSV compilation for Bluespec `bsc-2026.01` (`src/decoder.bsv`, `src/stage5.bsv`, `Makefile`, `sample_config/c64/rv64i_isa.yaml`, `build_scripts/c64_sim.sh`)
- Bootloader sequence for RV64 sign-extension: `lui; slli 32; srli 32; jr`
- Interleaved `boot.LSB` / `boot.MSB` parity mapping for 64-bit fetch
- 64-bit packing of `code.mem` for `BRAM2BELoad` (`DATA_WIDTH=64`)
- CI checkout failure on SHA-256 repositories (`GIT_DEFAULT_HASH=sha256`, `fetch-depth: 0`)

### Verified
- BSV rebuild: exit 0, 91 Verilog `.v` files generated
- Icarus Verilog elaboration: exit 0
- Boot chain: `0x1000 -> 0x80000000` with 15,000+ trace lines in `rtl.dump`
