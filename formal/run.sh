#!/bin/bash
# Run ONE formal check locally.   usage: formal/run.sh <core> <checks dir> <insn> <commit cycle>
# needs: OSS CAD Suite on PATH (source ~/oss-cad-suite/environment), curl, python3
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/.." && pwd)
CORE=${1:?core: cclass | cclass_m | cclass_c | cclass_mut}; DIR=${2:?checks dir: checks | checks_br | checks_cj}
INSN=${3:?insn, e.g. add}; CYC=${4:?commit cycle}
RF=${RF:-$HOME/riscv-formal-c992aa6}
if [ ! -d "$RF/checks" ]; then
  mkdir -p "$RF"; echo "fetching riscv-formal c992aa6 ..."
  curl -sSL --retry 5 https://codeload.github.com/YosysHQ/riscv-formal/tar.gz/c992aa61fdfe0846c5ed90324c596202a1c69b76 | tar xz -C "$RF" --strip-components=1
fi
command -v sby >/dev/null || { echo "sby not found - run: source ~/oss-cad-suite/environment"; exit 2; }
case "$CORE" in cclass) V=base;; cclass_m) V=m;; cclass_c) V=c;; cclass_mut) V=mut;; *) echo "unknown core $CORE"; exit 2;; esac
bash "$HERE/farm/build_core.sh" "$ROOT" "$RF" "$CORE" "$V"
export RF OUT="$ROOT/formal/out"; mkdir -p "$OUT"
bash "$HERE/farm/run_check.sh" "$CORE" "$DIR" "insn_$INSN" "$CYC" "$CYC" first
echo "--- result (formal/out/results.txt):"; tail -n 2 "$OUT/results.txt"
