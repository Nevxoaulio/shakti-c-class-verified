module tb_ai_accel;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  logic csr_valid = 0, csr_write = 0;
  logic [7:0] csr_addr = 0;
  logic [31:0] csr_wdata = 0, csr_rdata;
  logic csr_ready;
  logic mem_req, mem_we;
  logic [31:0] mem_addr, mem_wdata, mem_rdata;
  logic mem_ready;
  logic irq;

  ai_accel_top dut (
    .clk(clk), .rst_n(rst_n),
    .csr_valid(csr_valid), .csr_write(csr_write), .csr_addr(csr_addr),
    .csr_wdata(csr_wdata), .csr_rdata(csr_rdata), .csr_ready(csr_ready),
    .mem_req(mem_req), .mem_we(mem_we), .mem_addr(mem_addr),
    .mem_wdata(mem_wdata), .mem_rdata(mem_rdata), .mem_ready(mem_ready),
    .irq(irq)
  );

  logic [31:0] mem [0:16383];
  assign mem_ready = mem_req;
  always_comb begin
    if (mem_req && !mem_we) mem_rdata = mem[(mem_addr - 32'h80000000) >> 2];
    else mem_rdata = 32'h0;
  end
  always_ff @(posedge clk) if (mem_req && mem_we) mem[(mem_addr - 32'h80000000) >> 2] <= mem_wdata;

  task automatic csr_wr(input [7:0] a, input [31:0] d);
    @(posedge clk); csr_valid <= 1; csr_write <= 1; csr_addr <= a; csr_wdata <= d;
    @(posedge clk); csr_valid <= 0; csr_write <= 0;
  endtask

  integer cycles;
  logic [15:0] exp_out;
  logic [31:0] got;
  initial begin
    for (int i = 0; i < 16384; i++) mem[i] = 0;
    $readmemh("ai_accel/models/w1.hex", mem, 32'h400, 32'h43F);
    $readmemh("ai_accel/models/b1.hex", mem, 32'h440, 32'h447);
    $readmemh("ai_accel/models/w2.hex", mem, 32'h448, 32'h44F);
    $readmemh("ai_accel/models/b2.hex", mem, 32'h450, 32'h450);
    $readmemh("ai_accel/models/in.hex", mem, 32'h800, 32'h807);
    begin
      integer fd;
      fd = $fopen("ai_accel/models/expected.txt", "r");
      if (fd) begin void'($fscanf(fd, "%h", exp_out)); $fclose(fd); end
      else exp_out = 0;
    end
    repeat (5) @(posedge clk);
    rst_n <= 1;
    repeat (2) @(posedge clk);
    csr_wr(8'h10, 32'h80001000);
    csr_wr(8'h14, 32'h80002000);
    csr_wr(8'h18, 32'h80003000);
    cycles = 0;
    csr_wr(8'h00, 32'h1);
    while (!irq && cycles < 10000) begin @(posedge clk); cycles++; end
    @(posedge clk);
    got = mem[32'hC00];
    $display("INFER_CYCLES=%0d", cycles);
    $display("OUT_GOT=%04h EXP=%04h", got[15:0], exp_out);
    if (got[15:0] == exp_out) $display("AI_ACCEL_TEST=PASS");
    else $display("AI_ACCEL_TEST=FAIL");
    $finish;
  end
endmodule
