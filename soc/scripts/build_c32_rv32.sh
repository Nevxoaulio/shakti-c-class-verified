#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/../.."
LOG=soc/evidence/c32_build.log
: > "$LOG"

export PATH="$HOME/act/.venv/bin:$PATH"
export PIP_BREAK_SYSTEM_PACKAGES=1

{
  echo "=== tools ==="
  command -v soc_config; command -v python3; command -v bsc; command -v verilator
  echo "=== patch core32.yaml bus_width=32 ==="
  python3 - <<'PY'
import re, pathlib
p = pathlib.Path("sample_config/c32_imafcsu/core32.yaml")
s = p.read_text()
if re.search(r'bus_width:\s*\d+', s):
    s = re.sub(r'bus_width:\s*\d+', 'bus_width: 32', s)
else:
    s += "\nbus_protocol_configuration:\n  bus_width: 32\n"
p.write_text(s)
print("patched core32.yaml")
PY
  grep -n 'bus_width' sample_config/c32_imafcsu/core32.yaml || true

  echo "=== soc_config ==="
  soc_config \
    -ispec "$PWD/sample_config/c32_imafcsu/rv32i_isa.yaml" \
    -customspec "$PWD/sample_config/c32_imafcsu/rv32i_custom.yaml" \
    -cspec "$PWD/sample_config/c32_imafcsu/core32.yaml" \
    -gspec "$PWD/sample_config/c32_imafcsu/csr_grouping32.yaml" \
    -dspec "$PWD/sample_config/c32_imafcsu/rv32i_debug.yaml" \
    --verbose info 2>&1 | tee -a "$LOG"

  echo "=== makefile.inc after soc_config ==="
  grep -nE 'xlen=|RV32|RV64|buswidth=|ibuswidth=|dbuswidth=|XLEN|ISA=|paddr=|vaddr=' makefile.inc soc_config.inc 2>/dev/null | tee -a "$LOG"

  echo "=== generate_verilog ==="
  make -j1 generate_verilog 2>&1 | tee -a "$LOG"

  echo "=== link_verilator ==="
  make -j1 link_verilator 2>&1 | tee -a "$LOG"

  echo "=== generate_boot_files ==="
  make generate_boot_files 2>&1 | tee -a "$LOG" || true

  if [ -x obj_dir/VmkTbSoc ]; then
    cp -f obj_dir/VmkTbSoc obj_dir/VmkTbSoc_rv32
    echo "COPIED obj_dir/VmkTbSoc -> obj_dir/VmkTbSoc_rv32"
  fi
  ls -la obj_dir/VmkTbSoc* bin/out 2>/dev/null | tee -a "$LOG"
  echo "=== done $(date) ==="
} 2>&1 | tee "$LOG"
