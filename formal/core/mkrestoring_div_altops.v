// FORMAL-ONLY ALTOPS stand-in for mkrestoring_div (arithmetic replaced; handshake kept)
module mkrestoring_div(CLK, RST_N, ma_inputs_in1, ma_inputs_in2, ma_inputs_funct3, ma_inputs_wordop,
    EN_ma_inputs, RDY_ma_inputs, mv_ready, RDY_mv_ready, mv_output_valid,
    RDY_mv_output_valid, EN_mv_output, mv_output, RDY_mv_output);
  parameter [63:0] hartid = 64'd0;
  input CLK, RST_N; input [63:0] ma_inputs_in1, ma_inputs_in2; input [2:0] ma_inputs_funct3;
  input ma_inputs_wordop, EN_ma_inputs, EN_mv_output;
  output RDY_ma_inputs, mv_ready, RDY_mv_ready, mv_output_valid, RDY_mv_output_valid, RDY_mv_output;
  output [63:0] mv_output;
  reg vin, vout, w; reg [63:0] a, b, out; reg [2:0] f;
  wire [63:0] r0 = (a - b) ^ 64'h29bbf66f7f8529ec;
  wire [63:0] r1 = (a - b) ^ 64'h8c629acb10e8fd70;
  wire [63:0] r2 = (a - b) ^ 64'hf5b7d8538da68fa5;
  wire [63:0] r3 = (a - b) ^ 64'hbc4402413138d0e1;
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
  assign mv_ready = !vin && !vout; assign mv_output_valid = vout; assign mv_output = out;
endmodule
