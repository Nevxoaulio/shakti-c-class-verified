// Phase 2 fallback wrapper (C-Class integration via generated SoC).
// The actual core/bus/memory/peripheral logic is the BSV-generated SoC under
// build/hw/verilog (Shakti C-Class). This wrapper is the swap boundary.
module bharat_core_wrapper (
  input  logic CLK,
  input  logic RST_N
);
  mkTbSoc dut(.CLK(CLK), .RST_N(RST_N));
endmodule
