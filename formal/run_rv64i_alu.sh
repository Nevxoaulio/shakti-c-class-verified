#!/bin/bash
RFORMAL="${RFORMAL:-$HOME/riscv-formal}"
CHECKS_DIR="$RFORMAL/cores/c-class/checks"
SUM="${1:-/tmp/rv64i_alu_summary.txt}"
CHECKS="insn_add_ch0 insn_addi_ch0 insn_addiw_ch0 insn_addw_ch0 insn_and_ch0 insn_andi_ch0 insn_auipc_ch0 insn_lui_ch0 insn_or_ch0 insn_ori_ch0 insn_sll_ch0 insn_slli_ch0 insn_slliw_ch0 insn_sllw_ch0 insn_slt_ch0 insn_slti_ch0 insn_sltiu_ch0 insn_sltu_ch0 insn_sra_ch0 insn_srai_ch0 insn_sraiw_ch0 insn_sraw_ch0 insn_srl_ch0 insn_srli_ch0 insn_srliw_ch0 insn_srlw_ch0 insn_sub_ch0 insn_subw_ch0 insn_xor_ch0 insn_xori_ch0"
: > "$SUM"
cd "$CHECKS_DIR"
for c in $CHECKS; do
  [ -f "${c}.sby" ] || { echo "$c MISSING" | tee -a "$SUM"; continue; }
  t0=$(date +%s)
  rc=0
  sby -f "${c}.sby" > "/tmp/${c}.log" 2>&1 || rc=$?
  dt=$(( $(date +%s) - t0 ))
  res=$(grep -E "DONE \(" "/tmp/${c}.log" | tail -1)
  echo "$c rc=$rc time=${dt}s $res" | tee -a "$SUM"
done
echo "=== SUMMARY ==="
cat "$SUM"
