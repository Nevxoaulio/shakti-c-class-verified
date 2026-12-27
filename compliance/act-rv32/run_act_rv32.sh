#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
CFG=compliance/act-rv32/nexrv1-rv32imac.yaml
OUT=compliance/act-rv32/results_rv32.txt
echo "== rv32 ACT runner =="
echo "config: $CFG"
if [ ! -f "$CFG" ]; then echo "MISSING CONFIG"; exit 2; fi
if [ ! -x obj_dir/VmkTbSoc_rv32 ]; then
  echo "NO_RV32_CORE_BUILT -- this runner requires obj_dir/VmkTbSoc_rv32"
  echo "Build via: cd test_soc/c64_c32 && ... (C32 BSV build)"
  echo "SKIPPED" > "$OUT"
  exit 3
fi
echo "RV32 core present; use ACT flow at ~/act with this config; see README"
