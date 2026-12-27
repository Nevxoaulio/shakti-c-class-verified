#!/usr/bin/env python3
"""Make the C-extension variant of the RVFI wrapper (formal copy; the repo wrapper stays untouched).
 - instruction memory: every 16-bit halfword is a compressed instruction
 - rvfi_insn: 16-bit instruction zero-extended; register fields decoded from the C encodings
 - pc_wdata: pc+2 / pc+4 for non-jumps, next-commit lookahead for c.j/c.beqz/c.bnez/c.jr/c.jalr
 - non-trapping scope assumptions for compressed loads/stores (alignment)
 - FORMAL_C_SAFE_IMEM (control-flow checks): neighbours are c.nop/c.j/c.beqz/c.bnez only, targets in RAM
Every edit must match exactly once, otherwise the script aborts.
usage: patch_c.py <wrapper.sv>"""
import re, sys
p = sys.argv[1]
t = open(p).read()
def sub(pat, new):
    global t
    t, n = re.subn(pat, lambda m: new, t)
    assert n == 1, "patch failed (%d matches): %s" % (n, pat)

# 1. fetch: every halfword is a 16-bit instruction
sub(r"gi < 32; gi = gi \+ 1\) begin : g_no_c", "gi < 64; gi = gi + 1) begin : g_all_c")
sub(r"assume \(imem_flat\[gi\*32 \+: 2\] == 2'b11\)", "assume (imem_flat[gi*16 +: 2] != 2'b11)")

# 2. register-field decode for 16-bit instructions
FUNCS = r'''// ---- C-extension helpers: register fields of a 16-bit instruction ----
function [4:0] c_rs1f(input [15:0] cc);
  begin
    c_rs1f = 5'd0;
    case (cc[1:0])
      2'b00: case (cc[15:13])
               3'b000: c_rs1f = 5'd2;
               3'b010, 3'b011, 3'b110, 3'b111: c_rs1f = {2'b01, cc[9:7]};
               default: c_rs1f = 5'd0;
             endcase
      2'b01: case (cc[15:13])
               3'b000, 3'b001: c_rs1f = cc[11:7];
               3'b011: c_rs1f = (cc[11:7] == 5'd2) ? 5'd2 : 5'd0;
               3'b100, 3'b110, 3'b111: c_rs1f = {2'b01, cc[9:7]};
               default: c_rs1f = 5'd0;
             endcase
      2'b10: case (cc[15:13])
               3'b000: c_rs1f = cc[11:7];
               3'b010, 3'b011, 3'b110, 3'b111: c_rs1f = 5'd2;
               3'b100: c_rs1f = (!cc[12] && cc[6:2] != 5'd0) ? 5'd0 : cc[11:7];
               default: c_rs1f = 5'd0;
             endcase
      default: c_rs1f = 5'd0;
    endcase
  end
endfunction
function [4:0] c_rs2f(input [15:0] cc);
  begin
    case (cc[1:0])
      2'b00: c_rs2f = (cc[15:14] == 2'b11) ? {2'b01, cc[4:2]} : 5'd0;
      2'b01: c_rs2f = (cc[15:13] == 3'b100 && cc[11:10] == 2'b11) ? {2'b01, cc[4:2]} : 5'd0;
      2'b10: c_rs2f = (cc[15:14] == 2'b11 || (cc[15:13] == 3'b100 && cc[6:2] != 5'd0)) ? cc[6:2] : 5'd0;
      default: c_rs2f = 5'd0;
    endcase
  end
endfunction
// ---- Branch/jump 1-commit lookahead ----'''
sub(r"// ---- Branch/jump 1-commit lookahead ----", FUNCS)
sub(r"wire \[4:0\] clog_rs1_a\s*=\s*clog_insn\[19:15\];",
    "wire [4:0] clog_rs1_a = (clog_insn[1:0] != 2'b11) ? c_rs1f(clog_insn[15:0]) : clog_insn[19:15];")
sub(r"wire \[4:0\] clog_rs2_a\s*=\s*clog_insn\[24:20\];",
    "wire [4:0] clog_rs2_a = (clog_insn[1:0] != 2'b11) ? c_rs2f(clog_insn[15:0]) : clog_insn[24:20];")

# 3. branch/jump detection and pc_wdata for non-jumps
sub(r"wire is_branch_jump\s*=[^;]*;", r'''wire clog_is16 = (clog_insn[1:0] != 2'b11);
wire clog_c_bj = (clog_insn[1:0] == 2'b01 && clog_insn[15:13] >= 3'b101) ||
                 (clog_insn[1:0] == 2'b10 && clog_insn[15:13] == 3'b100 && clog_insn[6:2] == 5'd0 && clog_insn[11:7] != 5'd0);
wire is_branch_jump = clog_is16 ? clog_c_bj : ((clog_insn[6:0]==7'b1100011)||(clog_insn[6:0]==7'b1101111)||(clog_insn[6:0]==7'b1100111));''')
sub(r"pres_pc_wdata\s*=\s*pend_pkt\[306:243\]\s*\+\s*64'd4;",
    "pres_pc_wdata = pend_pkt[306:243] + ((pend_pkt[212:211] == 2'b11) ? 64'd4 : 64'd2);")
sub(r"pres_pc_wdata\s*=\s*clog_pc\s*\+\s*64'd4;",
    "pres_pc_wdata = clog_pc + ((clog_insn[1:0] == 2'b11) ? 64'd4 : 64'd2);")

# 4. presented instruction: mask 16-bit, rd suppression for branches/stores, rs addresses
sub(r"wire \[31:0\] p_insn\s*=\s*pres_pkt\[242:211\];",
    "wire [31:0] p_insn_raw = pres_pkt[242:211];\nwire p_is16 = (p_insn_raw[1:0] != 2'b11);\nwire [31:0] p_insn = p_is16 ? {16'h0, p_insn_raw[15:0]} : p_insn_raw;")
sub(r"wire p_is_branch_op\s*=\s*\(p_insn\[6:0\] == 7'b1100011\);",
    "wire p_is_branch_op = p_is16 ? (p_insn[1:0] == 2'b01 && p_insn[15:14] == 2'b11) : (p_insn[6:0] == 7'b1100011);")
sub(r"wire p_is_store_op\s*=\s*\(p_insn\[6:0\] == 7'b0100011\);",
    "wire p_is_store_op = p_is16 ? ((p_insn[1:0] == 2'b00 || p_insn[1:0] == 2'b10) && p_insn[15:14] == 2'b11) : (p_insn[6:0] == 7'b0100011);")
sub(r"assign rvfi_rs1_addr\s*=\s*p_insn\[19:15\];", "assign rvfi_rs1_addr = p_is16 ? c_rs1f(p_insn[15:0]) : p_insn[19:15];")
sub(r"assign rvfi_rs2_addr\s*=\s*p_insn\[24:20\];", "assign rvfi_rs2_addr = p_is16 ? c_rs2f(p_insn[15:0]) : p_insn[24:20];")

# 5. alignment assumptions for compressed loads/stores (non-trapping scope)
CBLOCK = r'''// ---- C-extension scope: non-trapping execution ----
wire [15:0] ci = p_insn[15:0];
wire [63:0] c_uimm_w   = {57'h0, ci[5], ci[12:10], ci[6], 2'b00};
wire [63:0] c_uimm_d   = {56'h0, ci[6:5], ci[12:10], 3'b000};
wire [63:0] c_uimm_wsp = {56'h0, ci[3:2], ci[12], ci[6:4], 2'b00};
wire [63:0] c_uimm_dsp = {55'h0, ci[4:2], ci[12], ci[6:5], 3'b000};
wire [63:0] c_uimm_wss = {56'h0, ci[8:7], ci[12:9], 2'b00};
wire [63:0] c_uimm_dss = {55'h0, ci[9:7], ci[12:10], 3'b000};
wire [63:0] c_ea_w   = pres_rs1 + c_uimm_w;
wire [63:0] c_ea_d   = pres_rs1 + c_uimm_d;
wire [63:0] c_ea_wsp = pres_rs1 + c_uimm_wsp;
wire [63:0] c_ea_dsp = pres_rs1 + c_uimm_dsp;
wire [63:0] c_ea_wss = pres_rs1 + c_uimm_wss;
wire [63:0] c_ea_dss = pres_rs1 + c_uimm_dss;
always @* begin
    if (pres_valid && p_is16) begin
        if (ci[1:0] == 2'b00 && (ci[15:13] == 3'b010 || ci[15:13] == 3'b110)) assume (c_ea_w[1:0]   == 2'b00);
        if (ci[1:0] == 2'b00 && (ci[15:13] == 3'b011 || ci[15:13] == 3'b111)) assume (c_ea_d[2:0]   == 3'b000);
        if (ci[1:0] == 2'b10 && ci[15:13] == 3'b010) assume (c_ea_wsp[1:0] == 2'b00);
        if (ci[1:0] == 2'b10 && ci[15:13] == 3'b011) assume (c_ea_dsp[2:0] == 3'b000);
        if (ci[1:0] == 2'b10 && ci[15:13] == 3'b110) assume (c_ea_wss[1:0] == 2'b00);
        if (ci[1:0] == 2'b10 && ci[15:13] == 3'b111) assume (c_ea_dss[2:0] == 3'b000);
    end
end
assign rvfi_valid = pres_valid;'''
sub(r"assign rvfi_valid\s*=\s*pres_valid;", CBLOCK)

# 6. control-flow safe-imem (only with FORMAL_C_SAFE_IMEM)
CSAFE = r'''
`ifdef FORMAL_C_SAFE_IMEM
// Scope: neighbours are c.nop / c.j / c.beqz / c.bnez / c.jr / c.jalr only (cannot trap); branch/jump
// targets stay inside the 4KB RAM at 0x80000000 (outside it the core traps).
genvar gsc;
generate
    for (gsc = 0; gsc < 64; gsc = gsc + 1) begin : g_c_safe
        wire [15:0] hw = imem_flat[gsc*16 +: 16];
        always @* assume (hw == 16'h0001 || (hw[1:0] == 2'b01 && hw[15:13] >= 3'b101) ||
                          (hw[1:0] == 2'b10 && hw[15:13] == 3'b100 && hw[6:2] == 5'd0 && hw[11:7] != 5'd0));
    end
endgenerate
wire [63:0] c_off_j = {{53{ci[12]}}, ci[8], ci[10:9], ci[6], ci[7], ci[2], ci[11], ci[5:3], 1'b0};
wire [63:0] c_off_b = {{56{ci[12]}}, ci[6:5], ci[2], ci[11:10], ci[4:3], 1'b0};
wire [63:0] c_tgt_j = p_pc + c_off_j;
wire [63:0] c_tgt_b = p_pc + c_off_b;
wire [63:0] c_tgt_r = pres_rs1 & ~64'd1;
always @* if (pres_valid && p_is16 && ci[1:0] == 2'b01) begin
    if (ci[15:13] == 3'b101) assume (c_tgt_j[63:12] == 52'h80000);
    if (ci[15:14] == 2'b11)  assume (c_tgt_b[63:12] == 52'h80000);
end
// c.jr / c.jalr: register target must be inside RAM
always @* if (pres_valid && p_is16 && ci[1:0] == 2'b10 && ci[15:13] == 3'b100 && ci[6:2] == 5'd0 && ci[11:7] != 5'd0)
    assume (c_tgt_r[63:12] == 52'h80000);
`endif
'''
sub(r"\nendmodule", "\n" + CSAFE + "\nendmodule")
open(p, "w").write(t)
print("C wrapper patched:", p)
