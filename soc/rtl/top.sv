module bharat_soc_top (
  input  logic CLK,
  input  logic RST_N
);
  bharat_core_wrapper u_core (.CLK(CLK), .RST_N(RST_N));
endmodule
