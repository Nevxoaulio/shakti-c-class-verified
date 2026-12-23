`ifndef CCLASS_RVFI_WRAPPER_SV
`define CCLASS_RVFI_WRAPPER_SV
// Shakti C-Class RVFI wrapper (formal).  Defines used by the check configs:
//   FORMAL_SYMREG                  architectural integer registers x1..x31 start with
//                                  arbitrary (constant) values instead of zero; the same
//                                  values feed the core register file and the shadow RF.
//   FORMAL_BRANCH_JUMP_SAFE_IMEM   instruction memory restricted to non-trapping
//                                  nop / branch / jal / jalr words (+ in-RAM jalr target).
//   FORMAL_REAL_ICACHE_DATA        (bram_stub.sv) I-cache data banks are real memories.

module rvfi_wrapper (
    input clock,
    input reset,
    `RVFI_OUTPUTS
);

// ---- Initial architectural register values (x1..x31) ----
`ifdef FORMAL_SYMREG
`rvformal_rand_const_reg [1983:0] init_regs;
`else
wire [1983:0] init_regs = 1984'h0;
`endif

// ---- AXI4 master wires ----
wire [31:0] i_araddr; wire [7:0] i_arlen; wire [2:0] i_arsize;
wire [3:0] i_arid; wire [2:0] i_arprot; wire [0:0] i_aruser;
wire [1:0] i_arburst; wire i_arvalid; wire i_arready;
wire i_rready; wire i_rvalid; wire [63:0] i_rdata; wire [1:0] i_rresp;
wire i_rlast; wire [3:0] i_rid; wire [0:0] i_ruser;

wire [31:0] i_awaddr; wire [7:0] i_awlen; wire [2:0] i_awsize;
wire [3:0] i_awid; wire [2:0] i_awprot; wire [0:0] i_awuser;
wire [1:0] i_awburst; wire [63:0] i_wdata; wire [7:0] i_wstrb;
wire i_wlast; wire [3:0] i_wid;

wire [31:0] d_araddr, d_awaddr;
wire [7:0] d_arlen, d_awlen;
wire [2:0] d_arsize, d_awsize;
wire [3:0] d_arid, d_awid;
wire [2:0] d_arprot, d_awprot;
wire [0:0] d_aruser, d_awuser;
wire [1:0] d_arburst, d_awburst;
wire d_arvalid, d_arready, d_rready, d_rvalid;
wire [63:0] d_rdata; wire [1:0] d_rresp; wire d_rlast; wire [3:0] d_rid; wire [0:0] d_ruser;
wire [63:0] d_wdata; wire [7:0] d_wstrb; wire d_wlast; wire [3:0] d_wid;
wire d_wvalid, d_wready;
wire d_awvalid, d_awready;
wire d_bready, d_bvalid; wire [1:0] d_bresp; wire [3:0] d_bid; wire [0:0] d_buser;

wire [309:0] commitlog;
wire commitlog_rdy;
wire mv_core_debugenable, mv_core_is_reset, mv_stop_count, mv_stop_timer;

// Reset stretcher (2 cycles after external release)
reg [7:0] rst_stretch;
always @(posedge clock) begin
    if (reset) rst_stretch <= 8'd0;
    else if (rst_stretch != 8'd255) rst_stretch <= rst_stretch + 8'd1;
end
wire core_reset = reset || (rst_stretch < 8'd2);

mkccore_axi4 #(.hartid(64'h0)) u_core (
    .CLK(clock), .RST_N(!core_reset), .resetpc(64'h0000_0000_8000_0000), .init_regs(init_regs),
    .master_i_ARADDR(i_araddr), .master_i_ARLEN(i_arlen), .master_i_ARSIZE(i_arsize),
    .master_i_ARID(i_arid), .master_i_ARPROT(i_arprot), .master_i_ARUSER(i_aruser),
    .master_i_ARBURST(i_arburst), .master_i_ARVALID(i_arvalid), .master_i_ARREADY(i_arready),
    .master_i_RREADY(i_rready), .master_i_RVALID(i_rvalid), .master_i_RDATA(i_rdata),
    .master_i_RRESP(i_rresp), .master_i_RLAST(i_rlast), .master_i_RID(i_rid), .master_i_RUSER(i_ruser),
    .master_i_AWADDR(i_awaddr), .master_i_AWLEN(i_awlen), .master_i_AWSIZE(i_awsize),
    .master_i_AWID(i_awid), .master_i_AWPROT(i_awprot), .master_i_AWUSER(i_awuser),
    .master_i_AWBURST(i_awburst), .master_i_AWVALID(), .master_i_AWREADY(1'b0),
    .master_i_WDATA(i_wdata), .master_i_WSTRB(i_wstrb), .master_i_WLAST(i_wlast),
    .master_i_WID(i_wid), .master_i_WVALID(), .master_i_WREADY(1'b0),
    .master_i_BREADY(), .master_i_BVALID(1'b0), .master_i_BRESP(2'b00),
    .master_i_BID(4'h0), .master_i_BUSER(1'b0),
    .master_d_ARADDR(d_araddr), .master_d_ARLEN(d_arlen), .master_d_ARSIZE(d_arsize),
    .master_d_ARID(d_arid), .master_d_ARPROT(d_arprot), .master_d_ARUSER(d_aruser),
    .master_d_ARBURST(d_arburst), .master_d_ARVALID(d_arvalid), .master_d_ARREADY(d_arready),
    .master_d_RREADY(d_rready), .master_d_RVALID(d_rvalid), .master_d_RDATA(d_rdata),
    .master_d_RRESP(d_rresp), .master_d_RLAST(d_rlast), .master_d_RID(d_rid), .master_d_RUSER(d_ruser),
    .master_d_AWADDR(d_awaddr), .master_d_AWLEN(d_awlen), .master_d_AWSIZE(d_awsize),
    .master_d_AWID(d_awid), .master_d_AWPROT(d_awprot), .master_d_AWUSER(d_awuser),
    .master_d_AWBURST(d_awburst), .master_d_AWVALID(d_awvalid), .master_d_AWREADY(d_awready),
    .master_d_WDATA(d_wdata), .master_d_WSTRB(d_wstrb), .master_d_WLAST(d_wlast),
    .master_d_WID(d_wid), .master_d_WVALID(d_wvalid), .master_d_WREADY(d_wready),
    .master_d_BREADY(d_bready), .master_d_BVALID(d_bvalid), .master_d_BRESP(d_bresp),
    .master_d_BID(d_bid), .master_d_BUSER(d_buser),
    .commitlog(commitlog), .RDY_commitlog(commitlog_rdy),
    .sb_clint_msip_put(1'b0), .EN_sb_clint_msip_put(1'b0),
    .sb_clint_mtip_put(1'b0), .EN_sb_clint_mtip_put(1'b0),
    .sb_clint_mtime_put(64'h0), .EN_sb_clint_mtime_put(1'b0),
    .sb_plic_meip_ex_i(1'b0), .EN_sb_plic_meip(1'b0),
    .sb_plic_seip_ex_i(1'b0), .EN_sb_plic_seip(1'b0),
    .ma_debugger_available_avail(1'b0), .ma_debug_interrupt__int(1'b0),
    .EN_ma_debug_interrupt(1'b0),
    .mv_core_debugenable(mv_core_debugenable), .mv_core_is_reset(mv_core_is_reset),
    .mv_stop_count(mv_stop_count), .mv_stop_timer(mv_stop_timer)
);

// ---- Formal AXI4 imem slave (burst capable, constant data) ----
`rvformal_rand_const_reg [1023:0] imem_flat;
// Formal scope RV64I (no C): force low 2 bits of every 32-bit word to 2'b11
// so hardware never decodes 16-bit compressed instructions (PC stays 4-aligned).
genvar gi;
generate
    for (gi = 0; gi < 32; gi = gi + 1) begin : g_no_c
        always @* assume (imem_flat[gi*32 +: 2] == 2'b11);
    end
endgenerate
reg i_pending; reg [31:0] i_araddr_lat; reg [3:0] i_arid_lat;
reg [7:0] i_arlen_lat; reg [7:0] i_beat_cnt;
always @(posedge clock) begin
    if (reset) begin
        i_pending<=0; i_beat_cnt<=0; i_araddr_lat<=0; i_arid_lat<=0; i_arlen_lat<=0;
    end else if (i_arvalid && i_arready) begin
        i_araddr_lat<=i_araddr; i_arid_lat<=i_arid; i_arlen_lat<=i_arlen; i_pending<=1; i_beat_cnt<=0;
    end else if (i_pending && i_rready) begin
        if (i_beat_cnt == i_arlen_lat) begin i_pending<=0; i_beat_cnt<=0; end
        else i_beat_cnt <= i_beat_cnt + 1;
    end
end
assign i_arready = !i_pending;
assign i_rvalid = i_pending;
assign i_rlast = i_pending && (i_beat_cnt == i_arlen_lat);
wire [3:0] fetch_idx = i_araddr_lat[6:3] + i_beat_cnt[3:0];
reg [63:0] fetch_rdata;
always @* case (fetch_idx)
    4'd0: fetch_rdata=imem_flat[0+:64]; 4'd1: fetch_rdata=imem_flat[64+:64];
    4'd2: fetch_rdata=imem_flat[128+:64]; 4'd3: fetch_rdata=imem_flat[192+:64];
    4'd4: fetch_rdata=imem_flat[256+:64]; 4'd5: fetch_rdata=imem_flat[320+:64];
    4'd6: fetch_rdata=imem_flat[384+:64]; 4'd7: fetch_rdata=imem_flat[448+:64];
    4'd8: fetch_rdata=imem_flat[512+:64]; 4'd9: fetch_rdata=imem_flat[576+:64];
    4'd10: fetch_rdata=imem_flat[640+:64]; 4'd11: fetch_rdata=imem_flat[704+:64];
    4'd12: fetch_rdata=imem_flat[768+:64]; 4'd13: fetch_rdata=imem_flat[832+:64];
    4'd14: fetch_rdata=imem_flat[896+:64]; default: fetch_rdata=imem_flat[960+:64];
endcase
assign i_rdata = fetch_rdata; assign i_rresp=2'b00; assign i_rid=i_arid_lat; assign i_ruser=0;

// ---- Formal AXI4 dmem slave (single outstanding R/W, OKAY) ----
`rvformal_rand_const_reg [63:0] dmem_const;
reg rd_active; reg [7:0] rd_len_lat; reg [7:0] rd_beat; reg [3:0] rd_id_lat; reg [31:0] rd_addr_lat;
assign d_arready = !rd_active;
wire d_ar_hs = d_arvalid && d_arready;
always @(posedge clock) begin
    if (reset) begin rd_active<=0; rd_beat<=0; rd_len_lat<=0; rd_id_lat<=0; rd_addr_lat<=0; end
    else if (d_ar_hs) begin rd_active<=1; rd_len_lat<=d_arlen; rd_id_lat<=d_arid; rd_addr_lat<=d_araddr; rd_beat<=0; end
    else if (rd_active && d_rready) begin
        if (rd_beat == rd_len_lat) rd_active<=0; else rd_beat<=rd_beat+1;
    end
end
assign d_rvalid = rd_active;
assign d_rlast = rd_active && (rd_beat == rd_len_lat);
assign d_rdata = dmem_const; assign d_rresp=2'b00; assign d_rid=rd_id_lat; assign d_ruser=0;

reg wr_active; reg [7:0] wr_len_lat; reg [7:0] wr_beat; reg [3:0] wr_id_lat; reg b_pending;
assign d_awready = !wr_active && !b_pending;
wire d_aw_hs = d_awvalid && d_awready;
assign d_wready = !b_pending && (wr_active || d_aw_hs);
wire d_w_hs = d_wvalid && d_wready;
always @(posedge clock) begin
    if (reset) begin wr_active<=0; wr_len_lat<=0; wr_beat<=0; wr_id_lat<=0; b_pending<=0; end
    else begin
        if (d_aw_hs) begin wr_active<=1; wr_len_lat<=d_awlen; wr_id_lat<=d_awid; wr_beat<=0; end
        if (d_w_hs) begin
            if (d_wlast || (!wr_active && d_aw_hs && d_awlen==0) || (wr_active && wr_beat==wr_len_lat)) begin
                b_pending<=1; wr_active<=0;
            end else wr_beat <= wr_beat + 1;
        end
        if (b_pending && d_bready) b_pending<=0;
    end
end
assign d_bvalid=b_pending; assign d_bresp=2'b00; assign d_bid=wr_id_lat; assign d_buser=0;

// ---- Commitlog decode (LSB-aligned union variants) ----
wire clog_valid = commitlog[309];
wire [1:0] clog_mode = commitlog[308:307];
wire [63:0] clog_pc = commitlog[306:243];
wire [31:0] clog_insn = commitlog[242:211];
wire [1:0] clog_tag = commitlog[210:209];

wire [63:0] clog_mem_addr = commitlog[208:145];
wire [63:0] clog_mem_data = commitlog[144:81];
wire [63:0] clog_mem_cdata = commitlog[80:17];
wire [2:0] clog_mem_access = commitlog[16:14];
wire [4:0] clog_mem_rd = commitlog[13:9];
wire clog_mem_irf = commitlog[8];
wire [2:0] clog_mem_size = commitlog[7:5];
wire [4:0] clog_mem_atomic = commitlog[4:0];

wire [11:0] clog_csr_addr = commitlog[146:135];
wire [63:0] clog_csr_wdata = commitlog[134:71];
wire [4:0] clog_csr_rd = commitlog[70:66];
wire [63:0] clog_csr_rdata = commitlog[65:2];
wire [1:0] clog_csr_op = commitlog[1:0];

wire [63:0] clog_reg_wdata = commitlog[74:11];
wire [4:0] clog_reg_rd = commitlog[10:6];
wire clog_reg_irf = commitlog[5];

// ---- Shadow RF (shadow_x_flat_case) ----
reg [2047:0] shadow_x_flat;
wire shadow_we = clog_valid && (
    (clog_tag==2'd3 && clog_reg_irf) ||
    (clog_tag==2'd1 && (clog_mem_access==3'd0 || clog_mem_access==3'd2) && clog_mem_irf) ||
    (clog_tag==2'd2)
);
wire [4:0] shadow_wa = (clog_tag==2'd3)?clog_reg_rd : (clog_tag==2'd1)?clog_mem_rd : clog_csr_rd;
wire [63:0] shadow_wd = (clog_tag==2'd3)?clog_reg_wdata : (clog_tag==2'd1)?clog_mem_cdata : clog_csr_rdata;
always @(posedge clock) begin
    if (reset) shadow_x_flat <= {init_regs, 64'h0};
    else if (shadow_we) begin
        case (shadow_wa)
            5'd1: shadow_x_flat[64 +: 64] <= shadow_wd;
            5'd2: shadow_x_flat[128 +: 64] <= shadow_wd;
            5'd3: shadow_x_flat[192 +: 64] <= shadow_wd;
            5'd4: shadow_x_flat[256 +: 64] <= shadow_wd;
            5'd5: shadow_x_flat[320 +: 64] <= shadow_wd;
            5'd6: shadow_x_flat[384 +: 64] <= shadow_wd;
            5'd7: shadow_x_flat[448 +: 64] <= shadow_wd;
            5'd8: shadow_x_flat[512 +: 64] <= shadow_wd;
            5'd9: shadow_x_flat[576 +: 64] <= shadow_wd;
            5'd10: shadow_x_flat[640 +: 64] <= shadow_wd;
            5'd11: shadow_x_flat[704 +: 64] <= shadow_wd;
            5'd12: shadow_x_flat[768 +: 64] <= shadow_wd;
            5'd13: shadow_x_flat[832 +: 64] <= shadow_wd;
            5'd14: shadow_x_flat[896 +: 64] <= shadow_wd;
            5'd15: shadow_x_flat[960 +: 64] <= shadow_wd;
            5'd16: shadow_x_flat[1024 +: 64] <= shadow_wd;
            5'd17: shadow_x_flat[1088 +: 64] <= shadow_wd;
            5'd18: shadow_x_flat[1152 +: 64] <= shadow_wd;
            5'd19: shadow_x_flat[1216 +: 64] <= shadow_wd;
            5'd20: shadow_x_flat[1280 +: 64] <= shadow_wd;
            5'd21: shadow_x_flat[1344 +: 64] <= shadow_wd;
            5'd22: shadow_x_flat[1408 +: 64] <= shadow_wd;
            5'd23: shadow_x_flat[1472 +: 64] <= shadow_wd;
            5'd24: shadow_x_flat[1536 +: 64] <= shadow_wd;
            5'd25: shadow_x_flat[1600 +: 64] <= shadow_wd;
            5'd26: shadow_x_flat[1664 +: 64] <= shadow_wd;
            5'd27: shadow_x_flat[1728 +: 64] <= shadow_wd;
            5'd28: shadow_x_flat[1792 +: 64] <= shadow_wd;
            5'd29: shadow_x_flat[1856 +: 64] <= shadow_wd;
            5'd30: shadow_x_flat[1920 +: 64] <= shadow_wd;
            5'd31: shadow_x_flat[1984 +: 64] <= shadow_wd;
            default: ;
        endcase
    end
end

// ---- Branch/jump 1-commit lookahead ----
wire [4:0] clog_rs1_a = clog_insn[19:15];
wire [4:0] clog_rs2_a = clog_insn[24:20];
reg [63:0] clog_rs1_val, clog_rs2_val;
always @* begin
    case (clog_rs1_a)
        5'd1: clog_rs1_val = shadow_x_flat[64 +: 64];
        5'd2: clog_rs1_val = shadow_x_flat[128 +: 64];
        5'd3: clog_rs1_val = shadow_x_flat[192 +: 64];
        5'd4: clog_rs1_val = shadow_x_flat[256 +: 64];
        5'd5: clog_rs1_val = shadow_x_flat[320 +: 64];
        5'd6: clog_rs1_val = shadow_x_flat[384 +: 64];
        5'd7: clog_rs1_val = shadow_x_flat[448 +: 64];
        5'd8: clog_rs1_val = shadow_x_flat[512 +: 64];
        5'd9: clog_rs1_val = shadow_x_flat[576 +: 64];
        5'd10: clog_rs1_val = shadow_x_flat[640 +: 64];
        5'd11: clog_rs1_val = shadow_x_flat[704 +: 64];
        5'd12: clog_rs1_val = shadow_x_flat[768 +: 64];
        5'd13: clog_rs1_val = shadow_x_flat[832 +: 64];
        5'd14: clog_rs1_val = shadow_x_flat[896 +: 64];
        5'd15: clog_rs1_val = shadow_x_flat[960 +: 64];
        5'd16: clog_rs1_val = shadow_x_flat[1024 +: 64];
        5'd17: clog_rs1_val = shadow_x_flat[1088 +: 64];
        5'd18: clog_rs1_val = shadow_x_flat[1152 +: 64];
        5'd19: clog_rs1_val = shadow_x_flat[1216 +: 64];
        5'd20: clog_rs1_val = shadow_x_flat[1280 +: 64];
        5'd21: clog_rs1_val = shadow_x_flat[1344 +: 64];
        5'd22: clog_rs1_val = shadow_x_flat[1408 +: 64];
        5'd23: clog_rs1_val = shadow_x_flat[1472 +: 64];
        5'd24: clog_rs1_val = shadow_x_flat[1536 +: 64];
        5'd25: clog_rs1_val = shadow_x_flat[1600 +: 64];
        5'd26: clog_rs1_val = shadow_x_flat[1664 +: 64];
        5'd27: clog_rs1_val = shadow_x_flat[1728 +: 64];
        5'd28: clog_rs1_val = shadow_x_flat[1792 +: 64];
        5'd29: clog_rs1_val = shadow_x_flat[1856 +: 64];
        5'd30: clog_rs1_val = shadow_x_flat[1920 +: 64];
        5'd31: clog_rs1_val = shadow_x_flat[1984 +: 64];
        default: clog_rs1_val = 64'h0;
    endcase
end
always @* begin
    case (clog_rs2_a)
        5'd1: clog_rs2_val = shadow_x_flat[64 +: 64];
        5'd2: clog_rs2_val = shadow_x_flat[128 +: 64];
        5'd3: clog_rs2_val = shadow_x_flat[192 +: 64];
        5'd4: clog_rs2_val = shadow_x_flat[256 +: 64];
        5'd5: clog_rs2_val = shadow_x_flat[320 +: 64];
        5'd6: clog_rs2_val = shadow_x_flat[384 +: 64];
        5'd7: clog_rs2_val = shadow_x_flat[448 +: 64];
        5'd8: clog_rs2_val = shadow_x_flat[512 +: 64];
        5'd9: clog_rs2_val = shadow_x_flat[576 +: 64];
        5'd10: clog_rs2_val = shadow_x_flat[640 +: 64];
        5'd11: clog_rs2_val = shadow_x_flat[704 +: 64];
        5'd12: clog_rs2_val = shadow_x_flat[768 +: 64];
        5'd13: clog_rs2_val = shadow_x_flat[832 +: 64];
        5'd14: clog_rs2_val = shadow_x_flat[896 +: 64];
        5'd15: clog_rs2_val = shadow_x_flat[960 +: 64];
        5'd16: clog_rs2_val = shadow_x_flat[1024 +: 64];
        5'd17: clog_rs2_val = shadow_x_flat[1088 +: 64];
        5'd18: clog_rs2_val = shadow_x_flat[1152 +: 64];
        5'd19: clog_rs2_val = shadow_x_flat[1216 +: 64];
        5'd20: clog_rs2_val = shadow_x_flat[1280 +: 64];
        5'd21: clog_rs2_val = shadow_x_flat[1344 +: 64];
        5'd22: clog_rs2_val = shadow_x_flat[1408 +: 64];
        5'd23: clog_rs2_val = shadow_x_flat[1472 +: 64];
        5'd24: clog_rs2_val = shadow_x_flat[1536 +: 64];
        5'd25: clog_rs2_val = shadow_x_flat[1600 +: 64];
        5'd26: clog_rs2_val = shadow_x_flat[1664 +: 64];
        5'd27: clog_rs2_val = shadow_x_flat[1728 +: 64];
        5'd28: clog_rs2_val = shadow_x_flat[1792 +: 64];
        5'd29: clog_rs2_val = shadow_x_flat[1856 +: 64];
        5'd30: clog_rs2_val = shadow_x_flat[1920 +: 64];
        5'd31: clog_rs2_val = shadow_x_flat[1984 +: 64];
        default: clog_rs2_val = 64'h0;
    endcase
end
wire is_branch_jump = (clog_insn[6:0]==7'b1100011)||(clog_insn[6:0]==7'b1101111)||(clog_insn[6:0]==7'b1100111);

reg pend_valid, pend_wait_pc;
reg [309:0] pend_pkt;
reg [63:0] pend_rs1_val, pend_rs2_val;
reg pres_valid;
reg [309:0] pres_pkt;
reg [63:0] pres_rs1, pres_rs2, pres_pc_wdata;

always @* begin
    pres_valid=0; pres_pkt=310'h0; pres_rs1=0; pres_rs2=0; pres_pc_wdata=0;
    if (pend_valid && !pend_wait_pc) begin
        pres_valid=1; pres_pkt=pend_pkt; pres_rs1=pend_rs1_val; pres_rs2=pend_rs2_val;
        pres_pc_wdata = pend_pkt[306:243] + 64'd4;
    end else if (pend_valid && pend_wait_pc) begin
        if (clog_valid) begin
            pres_valid=1; pres_pkt=pend_pkt; pres_rs1=pend_rs1_val; pres_rs2=pend_rs2_val;
            pres_pc_wdata = clog_pc;
        end
    end else begin
        if (clog_valid && !is_branch_jump) begin
            pres_valid=1; pres_pkt=commitlog; pres_rs1=clog_rs1_val; pres_rs2=clog_rs2_val;
            pres_pc_wdata = clog_pc + 64'd4;
        end
    end
end

always @(posedge clock) begin
    if (reset) begin
        pend_valid<=0; pend_wait_pc<=0; pend_pkt<=310'h0; pend_rs1_val<=0; pend_rs2_val<=0;
    end else if (pend_valid && !pend_wait_pc) begin
        if (clog_valid) begin
            pend_valid<=1; pend_wait_pc<=is_branch_jump; pend_pkt<=commitlog;
            pend_rs1_val<=clog_rs1_val; pend_rs2_val<=clog_rs2_val;
        end else pend_valid<=0;
    end else if (pend_valid && pend_wait_pc) begin
        if (clog_valid) begin
            pend_valid<=1; pend_wait_pc<=is_branch_jump; pend_pkt<=commitlog;
            pend_rs1_val<=clog_rs1_val; pend_rs2_val<=clog_rs2_val;
        end
    end else begin
        if (clog_valid && is_branch_jump) begin
            pend_valid<=1; pend_wait_pc<=1; pend_pkt<=commitlog;
            pend_rs1_val<=clog_rs1_val; pend_rs2_val<=clog_rs2_val;
        end
    end
end

// ---- RVFI outputs ----
reg [63:0] order_cnt;
always @(posedge clock) begin
    if (reset) order_cnt<=0; else if (pres_valid) order_cnt<=order_cnt+1;
end

wire [31:0] p_insn = pres_pkt[242:211];
wire [1:0] p_tag = pres_pkt[210:209];
wire [63:0] p_pc = pres_pkt[306:243];
wire [1:0] p_mode = pres_pkt[308:307];
wire [4:0] p_reg_rd = pres_pkt[10:6];
wire [4:0] p_mem_rd = pres_pkt[13:9];
wire [4:0] p_csr_rd = pres_pkt[70:66];
wire p_is_branch_op = (p_insn[6:0] == 7'b1100011); // BEQ/BNE/BLT/BGE/BLTU/BGEU
wire p_is_store_op  = (p_insn[6:0] == 7'b0100011); // SB/SH/SW/SD
wire [4:0] p_pkt_rd_raw = (p_tag==2'd3)?p_reg_rd : (p_tag==2'd1)?p_mem_rd : (p_tag==2'd2)?p_csr_rd : 5'h0;
wire [4:0] p_pkt_rd = (p_is_branch_op || p_is_store_op) ? 5'h0 : p_pkt_rd_raw;
wire [63:0] p_reg_wdata = pres_pkt[74:11];
wire [63:0] p_mem_cdata = pres_pkt[80:17];
wire [63:0] p_csr_rdata = pres_pkt[65:2];

// MEM fields from presented packet
wire [63:0] p_mem_addr_raw = pres_pkt[208:145];
wire [63:0] p_mem_data_raw = pres_pkt[144:81];
wire [2:0] p_mem_access = pres_pkt[16:14];
wire [2:0] p_mem_size = pres_pkt[7:5];
wire p_is_mem = (p_tag==2'd1);
wire [63:0] p_mem_addr_al = p_mem_addr_raw & ~64'd7;
wire [2:0] p_mem_off = p_mem_addr_raw[2:0];
reg [7:0] p_mem_mask;
always @* begin
    case (p_mem_size[1:0])
        2'd0: p_mem_mask = 8'h01 << p_mem_off;
        2'd1: p_mem_mask = 8'h03 << p_mem_off;
        2'd2: p_mem_mask = 8'h0F << p_mem_off;
        default: p_mem_mask = 8'hFF;
    endcase
end
wire [7:0] p_mem_rmask = (p_is_mem && p_mem_access==3'd0) ? p_mem_mask : 8'h0;
wire [7:0] p_mem_wmask = (p_is_mem && p_mem_access==3'd1) ? p_mem_mask : 8'h0;
reg [63:0] p_mem_rdata_rec;
always @* begin
    case (p_mem_size[1:0])
        2'd0: p_mem_rdata_rec = {56'h0, p_mem_cdata[7:0]} << (p_mem_off*8);
        2'd1: p_mem_rdata_rec = {48'h0, p_mem_cdata[15:0]} << (p_mem_off*8);
        2'd2: p_mem_rdata_rec = {32'h0, p_mem_cdata[31:0]} << (p_mem_off*8);
        default: p_mem_rdata_rec = p_mem_cdata;
    endcase
end
wire [63:0] p_mem_wdata = (p_is_mem && p_mem_access==3'd1) ? (p_mem_data_raw << (p_mem_off*8)) : 64'h0;

    // ALIGN_ASSUME_V2: RV64I non-trap scope alignment constraints
    wire [6:0] a_op = p_insn[6:0];
    wire [2:0] a_f3 = p_insn[14:12];
    wire [63:0] a_imm_i = {{52{p_insn[31]}}, p_insn[31:20]};
    wire [63:0] a_imm_s = {{52{p_insn[31]}}, p_insn[31:25], p_insn[11:7]};
    wire [63:0] a_eff_i = pres_rs1 + a_imm_i;
    wire [63:0] a_eff_s = pres_rs1 + a_imm_s;
    always @* begin
        if (pres_valid) begin
            if (a_op == 7'b1100011) assume (p_insn[8] == 1'b0);
            if (a_op == 7'b1101111) assume (p_insn[21] == 1'b0);
            if (a_op == 7'b1100111) assume (((pres_rs1 + a_imm_i) & 64'd3) == 64'd0);
            if (a_op == 7'b0000011) begin
                if (a_f3 == 3'b001) assume (a_eff_i[0] == 1'b0);
                if (a_f3 == 3'b010) assume (a_eff_i[1:0] == 2'b00);
                if (a_f3 == 3'b011) assume (a_eff_i[2:0] == 3'b000);
            end
            if (a_op == 7'b0100011) begin
                if (a_f3 == 3'b001) assume (a_eff_s[0] == 1'b0);
                if (a_f3 == 3'b010) assume (a_eff_s[1:0] == 2'b00);
                if (a_f3 == 3'b011) assume (a_eff_s[2:0] == 3'b000);
            end
        end
    end


assign rvfi_valid = pres_valid;
assign rvfi_order = order_cnt;
assign rvfi_insn = p_insn;
assign rvfi_trap = 1'b0;
assign rvfi_halt = 1'b0;
assign rvfi_intr = 1'b0;
assign rvfi_mode = p_mode;
assign rvfi_ixl = 2'b10;

assign rvfi_rs1_addr = p_insn[19:15];
assign rvfi_rs2_addr = p_insn[24:20];
assign rvfi_rs1_rdata = pres_rs1;
assign rvfi_rs2_rdata = pres_rs2;

assign rvfi_rd_addr = p_pkt_rd;
assign rvfi_rd_wdata = (p_pkt_rd==5'h0)?64'h0 :
                       (p_tag==2'd3)?p_reg_wdata :
                       (p_tag==2'd1)?p_mem_cdata :
                       (p_tag==2'd2)?p_csr_rdata : 64'h0;

assign rvfi_pc_rdata = p_pc;
assign rvfi_pc_wdata = pres_pc_wdata;

assign rvfi_mem_addr = p_is_mem ? p_mem_addr_al : 64'h0;
assign rvfi_mem_rmask = p_mem_rmask;
assign rvfi_mem_wmask = p_mem_wmask;
assign rvfi_mem_rdata = (p_is_mem && p_mem_access==3'd0) ? p_mem_rdata_rec : 64'h0;
assign rvfi_mem_wdata = p_mem_wdata;


    // Formal scope: RV64I IALIGN=32 — branch/jump targets must be 4-byte aligned.
    // Traps (misaligned target, illegal instr, etc.) are not carried in commitlog
    // (stage5 drops them), so rvfi_trap is tied 0 and formal covers non-trapping execution.
    always @* begin
        if (pres_valid && (p_insn[6:0] == 7'b1100011 ||
                           p_insn[6:0] == 7'b1101111 ||
                           p_insn[6:0] == 7'b1100111))
            assume(pres_pc_wdata[1:0] == 2'b00);
    end


`ifdef FORMAL_BRANCH_JUMP_SAFE_IMEM
genvar gsw;
generate
    for (gsw = 0; gsw < 32; gsw = gsw + 1) begin : g_safe_word
        wire [31:0] sw = imem_flat[gsw*32 +: 32];
        always @* assume( (sw == 32'h00000013) ||
                          (sw[6:0] == 7'b1100011 && sw[8] == 1'b0) ||
                          (sw[6:0] == 7'b1101111 && sw[21] == 1'b0) ||
                          (sw[6:0] == 7'b1100111 && sw[14:12] == 3'b000 && sw[21] == 1'b0) );
    end
endgenerate
`endif

`ifdef FORMAL_BRANCH_JUMP_SAFE_IMEM
// Scope: non-trapping execution. jalr target must be inside the 4KB RAM region
// at 0x80000000 (outside it the core takes an access-fault trap, which the
// commitlog does not expose to RVFI).
wire [63:0] a_jalr_tgt = (pres_rs1 + a_imm_i) & ~64'd1;
always @* if (pres_valid && a_op == 7'b1100111) assume (a_jalr_tgt[63:12] == 52'h80000);
`endif

endmodule
`endif
