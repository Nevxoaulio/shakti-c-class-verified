module mkfpu(CLK, RST_N,
    _start_m, EN__start, RDY__start,
    tx_output_notFull_b, tx_output_enq_rdy_b, tx_output_enq_ena, tx_output_enq_data,
    EN_flush, RDY_flush, fpu_ready, RDY_fpu_ready);
  input CLK, RST_N;
  input [211:0] _start_m;
  input EN__start;
  output RDY__start;
  input tx_output_notFull_b;
  input tx_output_enq_rdy_b;
  output tx_output_enq_ena;
  output [69:0] tx_output_enq_data;
  input EN_flush;
  output RDY_flush;
  output fpu_ready;
  output RDY_fpu_ready;

  assign RDY__start = 1'b1;
  assign tx_output_enq_ena = 1'b0;
  assign tx_output_enq_data = 70'd0;
  assign RDY_flush = 1'b1;
  assign fpu_ready = 1'b1;
  assign RDY_fpu_ready = 1'b1;
endmodule
