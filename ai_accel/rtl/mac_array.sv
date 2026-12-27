// MAC array: GROUPS groups x LANES lanes, signed Q15 multiply, 40-bit accumulate.
module mac_array #(
  parameter int GROUPS = 8,
  parameter int LANES  = 8,
  parameter int DATA_W = 16,
  parameter int ACC_W  = 40
)(
  input  logic clk,
  input  logic rst_n,
  input  logic clear,
  input  logic en,
  input  logic signed [DATA_W-1:0] a_flat [0:GROUPS*LANES-1],
  input  logic signed [DATA_W-1:0] b_flat [0:GROUPS*LANES-1],
  output logic signed [ACC_W-1:0] dot [0:GROUPS-1],
  output logic signed [ACC_W-1:0] acc [0:GROUPS-1]
);
  logic signed [ACC_W-1:0] sum_comb [0:GROUPS-1];
  always_comb begin
    for (int g = 0; g < GROUPS; g++) begin
      logic signed [ACC_W-1:0] s;
      s = '0;
      for (int l = 0; l < LANES; l++) begin
        s = s + ($signed(a_flat[g*LANES+l]) * $signed(b_flat[g*LANES+l]));
      end
      sum_comb[g] = s;
    end
  end
  always_comb begin
    for (int g = 0; g < GROUPS; g++) dot[g] = sum_comb[g];
  end
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (int g = 0; g < GROUPS; g++) acc[g] <= '0;
    end else begin
      for (int g = 0; g < GROUPS; g++) begin
        if (clear) acc[g] <= '0;
        else if (en) acc[g] <= acc[g] + sum_comb[g];
      end
    end
  end
endmodule
