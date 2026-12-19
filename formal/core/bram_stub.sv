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
    `rvformal_rand_const_reg [DATA_WIDTH-1:0] const_data;
    reg [DATA_WIDTH-1:0] out_reg;
    always @(posedge clka) begin
        if (ena) out_reg <= const_data;
    end
    assign douta = out_reg;
endmodule
