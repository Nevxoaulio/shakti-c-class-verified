module tb_mac_array_unit;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  logic clear = 0, en = 0;
  logic signed [15:0] a [0:63], b [0:63];
  logic signed [39:0] dot [0:7], acc [0:7];
  mac_array #(.GROUPS(8), .LANES(8)) dut (
    .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
    .a_flat(a), .b_flat(b), .dot(dot), .acc(acc)
  );
  initial begin
    for (int i = 0; i < 64; i++) begin a[i] = 0; b[i] = 0; end
    repeat(4) @(posedge clk);
    rst_n = 1;
    @(posedge clk);
    for (int i = 0; i < 64; i++) begin a[i] = 16'sd1; b[i] = 16'sd1; end
    #1;
    if (dot[0] == 40'sd8) $display("MAC_UNIT_TEST=PASS dot=%0d", dot[0]);
    else $display("MAC_UNIT_TEST=FAIL dot=%0d", dot[0]);
    $finish;
  end
endmodule
