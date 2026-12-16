`timescale 1ns/1ps
module tb_top;
    reg CLK   = 1'b0;
    reg RST_N = 1'b0;
    always #5 CLK = ~CLK;
    mkTbSoc dut(.CLK(CLK), .RST_N(RST_N));
    initial begin
        #10000;   // 1000 cycles reset (>= reset_cycles=512)
        RST_N = 1'b1;
        #50000;   // 5000 cycles run
        $finish;
    end
endmodule
