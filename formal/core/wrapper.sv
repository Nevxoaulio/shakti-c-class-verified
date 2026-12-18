// RVFI wrapper for Shakti C-Class (mkccore_axi4)
// For riscv-formal insn_* checks (rv64i first, extend later).

`ifndef CCLASS_RVFI_WRAPPER_SV
`define CCLASS_RVFI_WRAPPER_SV

module rvfi_wrapper (
    input clock,
    input reset,
    `RVFI_OUTPUTS
);

// ==========================================================================
// AXI4 master port wires
// ==========================================================================
// Instruction channel — read side
wire [31:0] i_araddr;   wire [7:0] i_arlen;   wire [2:0] i_arsize;
wire [3:0]  i_arid;     wire [2:0] i_arprot;  wire [0:0] i_aruser;
wire [1:0]  i_arburst;  wire       i_arvalid; wire       i_arready;
wire        i_rready;   wire       i_rvalid;  wire [63:0] i_rdata;
wire [1:0]  i_rresp;    wire       i_rlast;   wire [3:0]  i_rid;
wire [0:0]  i_ruser;

// Instruction channel — write side (core outputs; unused — leave as plain wires)
wire [31:0] i_awaddr;
wire [7:0]  i_awlen;
wire [2:0]  i_awsize;
wire [3:0]  i_awid;
wire [2:0]  i_awprot;
wire [0:0]  i_awuser;
wire [1:0]  i_awburst;
wire [63:0] i_wdata;
wire [7:0]  i_wstrb;
wire        i_wlast;
wire [3:0]  i_wid;

// Data channel (all unused)
wire [31:0] d_araddr, d_awaddr;
wire [7:0]  d_arlen,  d_awlen;
wire [2:0]  d_arsize, d_awsize;
wire [3:0]  d_arid,   d_awid;
wire [2:0]  d_arprot, d_awprot;
wire [0:0]  d_aruser, d_awuser;
wire [1:0]  d_arburst, d_awburst;
wire        d_arvalid, d_arready, d_rready, d_rvalid;
wire [63:0] d_rdata;
wire [1:0]  d_rresp;
wire        d_rlast;
wire [3:0]  d_rid;
wire [0:0]  d_ruser;
wire [63:0] d_wdata;
wire [7:0]  d_wstrb;
wire        d_wlast;
wire [3:0]  d_wid;
wire        d_wvalid, d_wready;
wire        d_awvalid, d_awready;
wire        d_bready, d_bvalid;
wire [1:0]  d_bresp;
wire [3:0]  d_bid;
wire [0:0]  d_buser;

// Commitlog
wire [309:0] commitlog;
wire         commitlog_rdy;

// Debug outputs (dummy wires)
wire mv_core_debugenable, mv_core_is_reset, mv_stop_count, mv_stop_timer;

// ==========================================================================
// Reset stretcher — hold core in reset for 8 cycles after external release
// BSV MakeReset chain + regfile init need more than 1 cycle of reset.
// ==========================================================================
reg [7:0] rst_stretch;
always @(posedge clock) begin
    if (reset) rst_stretch <= 8'd0;
    else if (rst_stretch != 8'd255) rst_stretch <= rst_stretch + 8'd1;
end
wire core_reset = reset || (rst_stretch < 8'd2);

// ==========================================================================
// Core instantiation
// ==========================================================================
mkccore_axi4 #(
    .hartid(64'h0)
) u_core (
    .CLK(clock),
    .RST_N(!core_reset),
    .resetpc(64'h0000_0000_8000_0000),

    // --- Instruction fetch: read side ---
    .master_i_ARADDR(i_araddr),
    .master_i_ARLEN(i_arlen),
    .master_i_ARSIZE(i_arsize),
    .master_i_ARID(i_arid),
    .master_i_ARPROT(i_arprot),
    .master_i_ARUSER(i_aruser),
    .master_i_ARBURST(i_arburst),
    .master_i_ARVALID(i_arvalid),
    .master_i_ARREADY(i_arready),
    .master_i_RREADY(i_rready),
    .master_i_RVALID(i_rvalid),
    .master_i_RDATA(i_rdata),
    .master_i_RRESP(i_rresp),
    .master_i_RLAST(i_rlast),
    .master_i_RID(i_rid),
    .master_i_RUSER(i_ruser),

    // --- Instruction fetch: write side (all outputs, unused) ---
    .master_i_AWADDR(i_awaddr),
    .master_i_AWLEN(i_awlen),
    .master_i_AWSIZE(i_awsize),
    .master_i_AWID(i_awid),
    .master_i_AWPROT(i_awprot),
    .master_i_AWUSER(i_awuser),
    .master_i_AWBURST(i_awburst),
    .master_i_AWVALID(),
    .master_i_AWREADY(1'b0),
    .master_i_WDATA(i_wdata),
    .master_i_WSTRB(i_wstrb),
    .master_i_WLAST(i_wlast),
    .master_i_WID(i_wid),
    .master_i_WVALID(),
    .master_i_WREADY(1'b0),
    .master_i_BREADY(),
    .master_i_BVALID(1'b0),
    .master_i_BRESP(2'b00),
    .master_i_BID(4'h0),
    .master_i_BUSER(1'b0),

    // --- Data channel ---
    .master_d_ARADDR(d_araddr),
    .master_d_ARLEN(d_arlen),
    .master_d_ARSIZE(d_arsize),
    .master_d_ARID(d_arid),
    .master_d_ARPROT(d_arprot),
    .master_d_ARUSER(d_aruser),
    .master_d_ARBURST(d_arburst),
    .master_d_ARVALID(d_arvalid),
    .master_d_ARREADY(d_arready),
    .master_d_RREADY(d_rready),
    .master_d_RVALID(d_rvalid),
    .master_d_RDATA(d_rdata),
    .master_d_RRESP(d_rresp),
    .master_d_RLAST(d_rlast),
    .master_d_RID(d_rid),
    .master_d_RUSER(d_ruser),
    .master_d_AWADDR(d_awaddr),
    .master_d_AWLEN(d_awlen),
    .master_d_AWSIZE(d_awsize),
    .master_d_AWID(d_awid),
    .master_d_AWPROT(d_awprot),
    .master_d_AWUSER(d_awuser),
    .master_d_AWBURST(d_awburst),
    .master_d_AWVALID(d_awvalid),
    .master_d_AWREADY(d_awready),
    .master_d_WDATA(d_wdata),
    .master_d_WSTRB(d_wstrb),
    .master_d_WLAST(d_wlast),
    .master_d_WID(d_wid),
    .master_d_WVALID(d_wvalid),
    .master_d_WREADY(d_wready),
    .master_d_BREADY(d_bready),
    .master_d_BVALID(d_bvalid),
    .master_d_BRESP(d_bresp),
    .master_d_BID(d_bid),
    .master_d_BUSER(d_buser),

    // --- Commitlog ---
    .commitlog(commitlog),
    .RDY_commitlog(commitlog_rdy),

    // --- Interrupt inputs (all tied to 0; EN_ must also be 0 or solver can fire interrupts) ---
    .sb_clint_msip_put(1'b0),
    .EN_sb_clint_msip_put(1'b0),
    .sb_clint_mtip_put(1'b0),
    .EN_sb_clint_mtip_put(1'b0),
    .sb_clint_mtime_put(64'h0),
    .EN_sb_clint_mtime_put(1'b0),
    .sb_plic_meip_ex_i(1'b0),
    .EN_sb_plic_meip(1'b0),
    .sb_plic_seip_ex_i(1'b0),
    .EN_sb_plic_seip(1'b0),

    // --- Debug ports ---
    .ma_debugger_available_avail(1'b0),
    .ma_debug_interrupt__int(1'b0),
    .EN_ma_debug_interrupt(1'b0),
    .mv_core_debugenable(mv_core_debugenable),
    .mv_core_is_reset(mv_core_is_reset),
    .mv_stop_count(mv_stop_count),
    .mv_stop_timer(mv_stop_timer)
    // All sbread_mv_csr_* / RDY_* outputs left unconnected (unused)
);

// ==========================================================================
// AXI4 instruction memory model (formal) — with burst support
// ==========================================================================
// 16 x 64-bit words = 128 bytes, flat register + case-based read.
`ifdef DIAG_FORCE_IMEM
wire [1023:0] imem_flat = {32{32'h003302B3}};
`else
`rvformal_rand_const_reg [1023:0] imem_flat;
`endif

reg        i_pending;
reg [31:0] i_araddr_lat;
reg [3:0]  i_arid_lat;
reg [7:0]  i_arlen_lat;
reg [7:0]  i_beat_cnt;

always @(posedge clock) begin
    if (reset) begin
        i_pending    <= 1'b0;
        i_beat_cnt   <= 8'h0;
        i_araddr_lat <= 32'h0;
        i_arid_lat   <= 4'h0;
        i_arlen_lat  <= 8'h0;
    end else if (i_arvalid && i_arready) begin
        // AR handshake
        i_araddr_lat <= i_araddr;
        i_arid_lat   <= i_arid;
        i_arlen_lat  <= i_arlen;
        i_pending    <= 1'b1;
        i_beat_cnt   <= 8'h0;
    end else if (i_pending && i_rready) begin
        // R handshake — advance beat or finish
        if (i_beat_cnt == i_arlen_lat) begin
            i_pending  <= 1'b0;
            i_beat_cnt <= 8'h0;
        end else begin
            i_beat_cnt <= i_beat_cnt + 8'h1;
        end
    end
end

assign i_arready = !i_pending;
assign i_rvalid  = i_pending;
assign i_rlast   = i_pending && (i_beat_cnt == i_arlen_lat);

// Word index = (araddr_word + beat) mod 16
wire [3:0] fetch_idx = i_araddr_lat[6:3] + i_beat_cnt[3:0];
reg [63:0] fetch_rdata;
always @* begin
    case (fetch_idx)
        4'd0:  fetch_rdata = imem_flat[   0 +: 64];
        4'd1:  fetch_rdata = imem_flat[  64 +: 64];
        4'd2:  fetch_rdata = imem_flat[ 128 +: 64];
        4'd3:  fetch_rdata = imem_flat[ 192 +: 64];
        4'd4:  fetch_rdata = imem_flat[ 256 +: 64];
        4'd5:  fetch_rdata = imem_flat[ 320 +: 64];
        4'd6:  fetch_rdata = imem_flat[ 384 +: 64];
        4'd7:  fetch_rdata = imem_flat[ 448 +: 64];
        4'd8:  fetch_rdata = imem_flat[ 512 +: 64];
        4'd9:  fetch_rdata = imem_flat[ 576 +: 64];
        4'd10: fetch_rdata = imem_flat[ 640 +: 64];
        4'd11: fetch_rdata = imem_flat[ 704 +: 64];
        4'd12: fetch_rdata = imem_flat[ 768 +: 64];
        4'd13: fetch_rdata = imem_flat[ 832 +: 64];
        4'd14: fetch_rdata = imem_flat[ 896 +: 64];
        4'd15: fetch_rdata = imem_flat[ 960 +: 64];
        default: fetch_rdata = 64'h0;
    endcase
end
assign i_rdata = fetch_rdata;
assign i_rresp = 2'b00;
assign i_rid   = i_arid_lat;
assign i_ruser = 1'b0;

// Data channel — dead slave (insn_add: no data access)
assign d_arready = 1'b0;
assign d_rvalid  = 1'b0;
assign d_rdata   = 64'h0;
assign d_rresp   = 2'b00;
assign d_rlast   = 1'b1;
assign d_rid     = 4'h0;
assign d_ruser   = 1'b0;
assign d_awready = 1'b0;
assign d_wready  = 1'b0;
assign d_bvalid  = 1'b0;
assign d_bresp   = 2'b00;
assign d_bid     = 4'h0;
assign d_buser   = 1'b0;

// ==========================================================================
// Commitlog decode (layout confirmed from mkTbSoc.v write_dump_file)
// ==========================================================================
wire        clog_valid    = commitlog[309];
wire [1:0]  clog_mode     = commitlog[308:307];
wire [63:0] clog_pc       = commitlog[306:243];
wire [31:0] clog_insn     = commitlog[242:211];
wire [1:0]  clog_tag      = commitlog[210:209];

// MEM variant (tag=1)
wire [63:0] clog_mem_addr   = commitlog[208:145];
wire [63:0] clog_mem_data   = commitlog[144:81];
wire [63:0] clog_mem_cdata  = commitlog[80:17];
wire [2:0]  clog_mem_access = commitlog[16:14];
wire [4:0]  clog_mem_rd     = commitlog[13:9];
wire        clog_mem_irf    = commitlog[8];
wire [2:0]  clog_mem_size   = commitlog[7:5];
wire [4:0]  clog_mem_atomic = commitlog[4:0];

// CSR variant (tag=2)
wire [11:0] clog_csr_addr   = commitlog[146:135];
wire [63:0] clog_csr_wdata  = commitlog[134:71];
wire [4:0]  clog_csr_rd     = commitlog[70:66];
wire [63:0] clog_csr_rdata  = commitlog[65:2];
wire [1:0]  clog_csr_op     = commitlog[1:0];

// REG variant (tag=3)
wire [63:0] clog_reg_wdata  = commitlog[74:11];
wire [4:0]  clog_reg_rd     = commitlog[10:6];
wire        clog_reg_irf    = commitlog[5];

// ==========================================================================
// Shadow register file — flat 2048-bit register (32 x 64-bit)
// ==========================================================================
reg [2047:0] shadow_x_flat;

wire        shadow_we = clog_valid && (
    (clog_tag == 2'd3) ||
    (clog_tag == 2'd1 && clog_mem_access == 3'd0) ||
    (clog_tag == 2'd2)
);

wire [4:0]  shadow_wa = (clog_tag == 2'd3) ? clog_reg_rd :
                        (clog_tag == 2'd1) ? clog_mem_rd :
                                             clog_csr_rd;

wire [63:0] shadow_wd = (clog_tag == 2'd3) ? clog_reg_wdata :
                        (clog_tag == 2'd1) ? clog_mem_cdata :
                                             clog_csr_rdata;

always @(posedge clock) begin
    if (reset) begin
        shadow_x_flat <= 2048'h0;
    end else if (shadow_we && shadow_wa != 5'h0) begin
        shadow_x_flat[shadow_wa*64 +: 64] <= shadow_wd;
    end
end

// ==========================================================================
// RVFI outputs
// ==========================================================================
reg [63:0] order_cnt;
always @(posedge clock) begin
    if (reset) order_cnt <= 64'h0;
    else if (clog_valid) order_cnt <= order_cnt + 64'h1;
end

wire [4:0] insn_rs1 = clog_insn[19:15];
wire [4:0] insn_rs2 = clog_insn[24:20];
wire [4:0] insn_rd  = clog_insn[11:7];

wire [63:0] rs1_val = (insn_rs1 == 5'h0) ? 64'h0
                    : shadow_x_flat[insn_rs1*64 +: 64];
wire [63:0] rs2_val = (insn_rs2 == 5'h0) ? 64'h0
                    : shadow_x_flat[insn_rs2*64 +: 64];

assign rvfi_valid     = clog_valid;
assign rvfi_order     = order_cnt;
assign rvfi_insn      = clog_insn;
assign rvfi_trap      = 1'b0;
assign rvfi_halt      = 1'b0;
assign rvfi_intr      = 1'b0;
assign rvfi_mode      = clog_mode;
assign rvfi_ixl       = 2'b10;

assign rvfi_rs1_addr  = insn_rs1;
assign rvfi_rs2_addr  = insn_rs2;
assign rvfi_rs1_rdata = rs1_val;
assign rvfi_rs2_rdata = rs2_val;

assign rvfi_rd_addr   = insn_rd;
assign rvfi_rd_wdata  = (insn_rd == 5'h0) ? 64'h0 :
                        (clog_tag == 2'd3) ? clog_reg_wdata :
                        (clog_tag == 2'd1) ? clog_mem_cdata :
                        (clog_tag == 2'd2) ? clog_csr_rdata :
                                             64'h0;

assign rvfi_pc_rdata  = clog_pc;
assign rvfi_pc_wdata  = clog_pc + 64'd4;

assign rvfi_mem_addr  = 64'h0;
assign rvfi_mem_rmask = 8'h0;
assign rvfi_mem_wmask = 8'h0;
assign rvfi_mem_rdata = 64'h0;
assign rvfi_mem_wdata = 64'h0;


`ifdef DIAG_COVERS
always @* if (!reset) cover (i_arvalid);
always @* if (!reset) cover (i_rvalid);
always @* if (!reset) cover (i_arvalid && i_arready);
always @* if (!reset) cover (!mv_core_is_reset);
always @* if (!reset) cover (rst_stretch == 8'd8);
always @* if (!reset) cover (clog_valid);
`endif

endmodule

`endif
