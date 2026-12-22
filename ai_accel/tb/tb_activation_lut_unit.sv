module tb_activation_lut_unit;
  logic signed [15:0] x;
  logic signed [15:0] val;
  activation_lut dut (.x(x), .val(val));
  logic signed [15:0] tx [0:2];
  logic signed [15:0] te [0:2];
  int pass = 0;
  initial begin
    tx[0] = 16'sh0000; te[0] = 16'sh4000;  // x=0     -> 16384
    tx[1] = 16'sh7FFF; te[1] = 16'sh5D60;  // x=32767 -> 23904
    tx[2] = 16'sh8000; te[2] = 16'sh226C;  // x=-32768-> 8812
    for (int i = 0; i < 3; i++) begin
      x = tx[i]; #1;
      if (val == te[i]) begin
        $display("LUT_UNIT[%0d] x=%0d val=%0d exp=%0d PASS", i, x, val, te[i]);
        pass++;
      end else
        $display("LUT_UNIT[%0d] x=%0d val=%0d exp=%0d FAIL", i, x, val, te[i]);
    end
    if (pass == 3) $display("LUT_UNIT_TEST=PASS");
    else $display("LUT_UNIT_TEST=FAIL pass=%0d/3", pass);
    $finish;
  end
endmodule
