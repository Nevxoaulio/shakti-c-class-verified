`timescale 1ns/1ps
module tb_top;
    reg CLK   = 1'b0;
    reg RST_N = 1'b0;
    always #5 CLK = ~CLK;
    mkTbSoc dut(.CLK(CLK), .RST_N(RST_N));
    initial begin
        #10000;
        RST_N = 1'b1;
        $display("[tb] reset released at %0t", $time);
        repeat (250) begin
            #500000;
            $display("[tb] heartbeat at %0t", $time);
        end
        $display("[tb] TIMEOUT after 12.5M cycles");
        $finish;
    end
endmodule
