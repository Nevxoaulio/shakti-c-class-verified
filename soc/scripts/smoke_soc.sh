#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/../.."
mkdir -p soc/evidence
{
  echo "== modules (head) =="
  grep -h '^module ' build/hw/verilog/*.v 2>/dev/null | head -60
  echo "== tb files =="
  ls -la tb_top.v soc/tb/tb_top.v 2>/dev/null
  echo "== run VmkTbSoc (15s cap) =="
  if [ -x obj_dir/VmkTbSoc ]; then
    timeout 15 ./obj_dir/VmkTbSoc 2>&1 | head -120
    echo "rc=$?"
  else
    echo "NO_BINARY"
  fi
  echo "== app_log =="
  ls -la app_log 2>/dev/null
  head -20 app_log 2>/dev/null
} > soc/evidence/soc_smoke.log 2>&1
cat soc/evidence/soc_smoke.log
