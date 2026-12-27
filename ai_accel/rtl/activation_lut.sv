module activation_lut (
  input  logic signed [15:0] x,
  output logic signed [15:0] val
);
  logic [7:0] idx;
  logic [15:0] rom [0:255];
  assign idx = x[15:8];
  initial $readmemh("ai_accel/rtl/activation_lut.mem", rom);
  assign val = $signed(rom[idx]);
endmodule
