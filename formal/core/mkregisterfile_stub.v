// FORMAL-ONLY register file for mkregisterfile.
// init_regs carries the initial values of x1..x31 (31 x 64 bit) from the RVFI wrapper;
// with FORMAL_SYMREG they are arbitrary constants, otherwise zero.
module mkregisterfile(CLK, RST_N, init_regs,
    read_rs1_addr, read_rs1_rs1type, EN_read_rs1, read_rs1, RDY_read_rs1,
    read_rs2_addr, read_rs2_rs2type, EN_read_rs2, read_rs2, RDY_read_rs2,
    read_rs3_addr, EN_read_rs3, read_rs3, RDY_read_rs3,
    commit_rd_c, EN_commit_rd, RDY_commit_rd);
  parameter [63:0] hartid = 64'd0;
  input CLK; input RST_N;
  input [1983:0] init_regs;
  input [4:0] read_rs1_addr; input read_rs1_rs1type; input EN_read_rs1;
  output [63:0] read_rs1; output RDY_read_rs1;
  input [4:0] read_rs2_addr; input read_rs2_rs2type; input EN_read_rs2;
  output [63:0] read_rs2; output RDY_read_rs2;
  input [4:0] read_rs3_addr; input EN_read_rs3;
  output [63:0] read_rs3; output RDY_read_rs3;
  input [74:0] commit_rd_c; input EN_commit_rd; output RDY_commit_rd;

  reg [63:0] xrf [0:31];
  integer i;
  always @(posedge CLK or negedge RST_N) begin
    if (!RST_N) begin
      xrf[0] <= 64'd0;
      for (i = 1; i < 32; i = i + 1) xrf[i] <= init_regs[(i-1)*64 +: 64];
    end else if (EN_commit_rd && !commit_rd_c[69] && commit_rd_c[68:64] != 5'd0) begin
      xrf[commit_rd_c[68:64]] <= commit_rd_c[63:0];
    end
  end
  assign read_rs1 = (read_rs1_addr == 5'd0) ? 64'd0 : xrf[read_rs1_addr];
  assign read_rs2 = (read_rs2_addr == 5'd0) ? 64'd0 : xrf[read_rs2_addr];
  assign read_rs3 = 64'd0;
  assign RDY_read_rs1 = 1'b1;
  assign RDY_read_rs2 = 1'b1;
  assign RDY_read_rs3 = 1'b1;
  assign RDY_commit_rd = 1'b1;
endmodule
