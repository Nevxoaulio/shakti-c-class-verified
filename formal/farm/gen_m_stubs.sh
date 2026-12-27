#!/bin/bash
# Writes the FORMAL-ONLY ALTOPS stand-ins for the M extension into <dir>:
# arithmetic replaced by the riscv-formal ALTOPS operation (handshake, sign/word handling kept).
# usage: gen_m_stubs.sh <hw_nobram dir>
set -euo pipefail
D=$1
gen() { # $1 module, $2 ready-expr, $3 r0 expr, $4 r1, $5 r2, $6 r3
cat > $D/$1.v <<EOT
// FORMAL-ONLY ALTOPS stand-in for $1: arithmetic replaced, handshake kept.
module $1(CLK, RST_N, ma_inputs_in1, ma_inputs_in2, ma_inputs_funct3, ma_inputs_wordop,
    EN_ma_inputs, RDY_ma_inputs, mv_ready, RDY_mv_ready, mv_output_valid,
    RDY_mv_output_valid, EN_mv_output, mv_output, RDY_mv_output);
  parameter [63:0] hartid = 64'd0;
  input CLK, RST_N; input [63:0] ma_inputs_in1, ma_inputs_in2; input [2:0] ma_inputs_funct3;
  input ma_inputs_wordop, EN_ma_inputs, EN_mv_output;
  output RDY_ma_inputs, mv_ready, RDY_mv_ready, mv_output_valid, RDY_mv_output_valid, RDY_mv_output;
  output [63:0] mv_output;
  reg vin, vout, w; reg [63:0] a, b, out; reg [2:0] f;
  wire [63:0] r0 = $3;
  wire [63:0] r1 = $4;
  wire [63:0] r2 = $5;
  wire [63:0] r3 = $6;
  wire [63:0] r  = (f[1:0]==2'd0) ? r0 : (f[1:0]==2'd1) ? r1 : (f[1:0]==2'd2) ? r2 : r3;
  wire [63:0] res = w ? {{32{r[31]}}, r[31:0]} : r;
  always @(posedge CLK) begin
    if (!RST_N) begin vin <= 0; vout <= 0; out <= 0; a <= 0; b <= 0; f <= 0; w <= 0; end
    else begin
      if (EN_ma_inputs) begin vin <= 1; a <= ma_inputs_in1; b <= ma_inputs_in2; f <= ma_inputs_funct3; w <= ma_inputs_wordop; end
      else if (vin && !vout) begin out <= res; vout <= 1; vin <= 0; end
      if (EN_mv_output) vout <= 0;
    end
  end
  assign RDY_ma_inputs = 1'b1; assign RDY_mv_ready = 1'b1; assign RDY_mv_output_valid = 1'b1; assign RDY_mv_output = 1'b1;
  assign mv_ready = $2; assign mv_output_valid = vout; assign mv_output = out;
endmodule
EOT
}
# funct3[1:0] = 0,1,2,3 -> mul,mulh,mulhsu,mulhu  /  div,divu,rem,remu   (masks from riscv-formal insns/insn_*.v)
gen mkcombo_mul     '!vin'          "(a + b) ^ 64'h2cdf52a55876063e" "(a + b) ^ 64'h15d01651f6583fb7" "(a - b) ^ 64'hea3969edecfbe137" "(a + b) ^ 64'hd13db50d949ce5e8"
gen mkrestoring_div '!vin && !vout' "(a - b) ^ 64'h29bbf66f7f8529ec" "(a - b) ^ 64'h8c629acb10e8fd70" "(a - b) ^ 64'hf5b7d8538da68fa5" "(a - b) ^ 64'hbc4402413138d0e1"
echo "M stand-ins written to $D"
