# Contributing

This fork aims to keep the Shakti C-Class RISC-V core reproducible on modern toolchains (Ubuntu 24.04, bsc 2026.01, Icarus Verilog).

## Reporting issues
Include:
- OS and `bsc --version` / `iverilog -V`
- Exact commands run
- `rtl.dump` head/tail and `/tmp/sim.log`

## Pull requests
- Keep changes focused
- Update `CHANGELOG.md`
- Ensure CI (`Verify Build`) stays green

## Credits
All original core RTL/BSV and architecture credit belongs to the Shakti / C-Class team at IIT Madras and CDAC contributors (see `README.md`).
