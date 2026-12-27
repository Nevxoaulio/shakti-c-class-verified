// FORMAL-ONLY model of bram_1rw_rf (replaces the real block RAM).
//  * tag arrays and D-cache data banks: every read returns a per-instance arbitrary
//    constant (over-approximation; the RVFI checks do not depend on D-cache contents).
//  * I-cache data banks (DATA_WIDTH == 32) with FORMAL_REAL_ICACHE_DATA: a real
//    read-first memory (same behaviour as common_verilog/bram_1rw_rf.v), so a cache
//    hit returns exactly what an AXI fill wrote.  The instruction stream is then
//    always the formal imem (imem_flat), also after the first line fill.
module bram_1rw_rf #(
    parameter ADDR_WIDTH = 1,
    parameter DATA_WIDTH = 1,
    parameter MEMSIZE    = 1
)(
    input                       clka,
    input                       ena,
    input                       wea,
    input  [ADDR_WIDTH-1:0]     addra,
    input  [DATA_WIDTH-1:0]     dina,
    output [DATA_WIDTH-1:0]     douta
);
`ifdef FORMAL_REAL_ICACHE_DATA
    generate if (DATA_WIDTH == 32) begin : g_real
        reg [DATA_WIDTH-1:0] ram [0:MEMSIZE-1];
        reg [DATA_WIDTH-1:0] out_reg;
        always @(posedge clka) begin
            if (ena) begin
                if (wea) ram[addra] <= dina;
                out_reg <= ram[addra];
            end
        end
        assign douta = out_reg;
    end else begin : g_const
        `rvformal_rand_const_reg [DATA_WIDTH-1:0] const_data;
        reg [DATA_WIDTH-1:0] out_reg;
        always @(posedge clka) begin
            if (ena) out_reg <= const_data;
        end
        assign douta = out_reg;
    end endgenerate
`else
    `rvformal_rand_const_reg [DATA_WIDTH-1:0] const_data;
    reg [DATA_WIDTH-1:0] out_reg;
    always @(posedge clka) begin
        if (ena) out_reg <= const_data;
    end
    assign douta = out_reg;
`endif
endmodule
