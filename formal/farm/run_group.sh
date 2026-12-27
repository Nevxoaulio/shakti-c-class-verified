#!/bin/bash
# usage: run_group.sh <core> <dir> <par> <start> <max> "<insn names>" [first|all]
#   first: one run_check per insn (steps up while PREUNSAT)
#   all  : every (insn, cycle) pair of the window is its own run, <par> at a time
set -u
CORE=$1; DIR=$2; PAR=$3; START=$4; MAX=$5; INSNS=$6; MODE=${7:-first}
HERE=$(cd "$(dirname "$0")" && pwd)
export RF OUT DEADLINE ATT_TO CORE DIR
if [ "$MODE" = all ]; then
  for i in $INSNS; do for c in $(seq "$START" "$MAX"); do echo "$i $c"; done; done \
    | xargs -P "$PAR" -L 1 bash -c "bash '$HERE/run_check.sh' \"\$CORE\" \"\$DIR\" \"insn_\$0\" \"\$1\" \"\$1\" first"
else
  printf '%s\n' $INSNS | xargs -P "$PAR" -I{} bash "$HERE/run_check.sh" "$CORE" "$DIR" "insn_{}" "$START" "$MAX" first
fi
