# Linux boot on Shakti C-Class (RV64)

Linux 7.4 boots to BusyBox user space on the Shakti C-Class core in Verilator
RTL simulation, with local RTL, firmware and configuration changes.

Evidence: `shell_demo.log` shows `/init` running and `USERSPACE TEST DONE`.

## Not yet verified
- Interactive shell input
- FPGA hardware
- Hardened firmware memory protection

The public files here are not enough to reproduce the boot. The patch set and
build recipe are private; contact via GitHub issues.

Upstream Shakti C-Class code remains under its original license (`LICENSE.iitm`).
