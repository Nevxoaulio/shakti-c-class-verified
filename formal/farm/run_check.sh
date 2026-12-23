#!/bin/bash
# Run one riscv-formal check, stepping the commit cycle up while the check is PREUNSAT
# (= no execution reaches that instruction at that cycle yet).
# usage: run_check.sh <core> <checks dir> <insn> <start cycle> <max cycle> [first|all]
#   first: step up while PREUNSAT, stop at the first feasible cycle
#   all  : check EVERY cycle in [start,max] (different cycles = different scenarios)
# env:   RF (riscv-formal dir), OUT (result dir), DEADLINE (epoch seconds, optional)
# Appends one line per attempt to $OUT/results.txt :  STATUS|core|dir|insn|cycle|seconds|yosys
set -u
CORE=$1; DIR=$2; INSN=$3; N=$4; MAX=$5; MODE=${6:-first}; ATT_TO=${ATT_TO:-7200}
RF=${RF:?RF not set}; OUT=${OUT:?OUT not set}; mkdir -p "$OUT"
[ -f "$HOME/oss-cad-suite/environment" ] && source "$HOME/oss-cad-suite/environment" >/dev/null 2>&1
cd "$RF/cores/$CORE/$DIR" || { echo "ERROR|$CORE|$DIR|$INSN|-|0|no such dir" >> "$OUT/results.txt"; exit 2; }
[ -f "${INSN}_ch0.sby" ] || { echo "ERROR|$CORE|$DIR|$INSN|-|0|no ${INSN}_ch0.sby" >> "$OUT/results.txt"; exit 2; }
YV=$(yosys -V 2>/dev/null | head -1 | cut -d' ' -f1-2)
last=none; real=0
while [ "$N" -le "$MAX" ]; do
  sed -E "s/^depth .*/depth $((N+1))/; s/^skip .*/skip $N/; s/(RISCV_FORMAL_CHECK_CYCLE) [0-9]+/\1 $N/" "${INSN}_ch0.sby" > "${INSN}_c$N.sby"
  TAG="${CORE}__${DIR}__${INSN}__c$N"; LOG="$OUT/$TAG.log"
  TO=$ATT_TO; if [ -n "${DEADLINE:-}" ]; then R=$(( DEADLINE - $(date +%s) )); [ "$R" -lt "$TO" ] && TO=$R; fi
  if [ "$TO" -lt 120 ]; then echo "TIMEOUT|$CORE|$DIR|$INSN|$N|0|$YV (job deadline)" >> "$OUT/results.txt"; exit 1; fi
  t0=$(date +%s)
  timeout "$TO" sby -f -d "wd_${INSN}_c$N" "${INSN}_c$N.sby" > "$LOG" 2>&1; rc=$?
  t1=$(date +%s)
  if   grep -q "DONE (PASS" "$LOG";                                  then st=PASS
  elif grep -q "DONE (FAIL" "$LOG";                                  then st=FAIL
  elif grep -qE "PREUNSAT|Assumptions are unsatisfiable" "$LOG";     then st=PREUNSAT
  elif [ "$rc" -eq 124 ];                                            then st=TIMEOUT
  else st=ERROR; fi
  echo "$st|$CORE|$DIR|$INSN|$N|$((t1-t0))|$YV" >> "$OUT/results.txt"
  if [ "$st" = FAIL ]; then
    mkdir -p "$OUT/cex_$TAG"
    cp "${INSN}_c$N.sby" "$OUT/cex_$TAG/" 2>/dev/null
    for f in trace.vcd trace.yw trace_tb.v; do
      [ -f "wd_${INSN}_c$N/engine_0/$f" ] && gzip -c "wd_${INSN}_c$N/engine_0/$f" > "$OUT/cex_$TAG/$f.gz"
    done
  fi
  rm -rf "wd_${INSN}_c$N"
  last=$st; [ "$st" != PREUNSAT ] && real=1
  if [ "$MODE" = all ] || [ "$st" = PREUNSAT ]; then N=$((N+1)); continue; fi
  break
done
[ "$real" = 0 ] && echo "NO_FEASIBLE_CYCLE|$CORE|$DIR|$INSN|$MAX|0|$YV" >> "$OUT/results.txt"
exit 0
