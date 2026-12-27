module mkrestoring_div(CLK, RST_N,
    ma_inputs_in1, ma_inputs_in2, ma_inputs_funct3, ma_inputs_wordop,
    EN_ma_inputs, RDY_ma_inputs,
    mv_ready, RDY_mv_ready,
    mv_output_valid, RDY_mv_output_valid,
    EN_mv_output, mv_output, RDY_mv_output);
  parameter [63:0] hartid = 64'd0;
  input CLK, RST_N;
  input [63:0] ma_inputs_in1, ma_inputs_in2;
  input [2:0] ma_inputs_funct3;
  input ma_inputs_wordop, EN_ma_inputs;
  output RDY_ma_inputs;
  output mv_ready, RDY_mv_ready;
  output mv_output_valid, RDY_mv_output_valid;
  input EN_mv_output;
  output [63:0] mv_output;
  output RDY_mv_output;

  assign RDY_ma_inputs = 1'b1;
  assign mv_ready = 1'b1;
  assign RDY_mv_ready = 1'b1;
  assign mv_output_valid = 1'b0;
  assign RDY_mv_output_valid = 1'b1;
  assign mv_output = 64'd0;
  assign RDY_mv_output = 1'b1;
endmodule
