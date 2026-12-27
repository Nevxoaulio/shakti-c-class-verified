#!/usr/bin/env python3
"""Per-step table of selected signals from a VCD (e.g. a riscv-formal counterexample).
usage: vcdtab.py trace.vcd [name ...]      names = wrapper-level signal names (default list below)"""
import sys, re
DEFAULT = ["reset", "clog_valid", "clog_pc", "clog_insn", "pend_valid", "pend_wait_pc", "pres_valid",
           "rvfi_valid", "rvfi_order", "rvfi_pc_rdata", "rvfi_pc_wdata", "rvfi_insn", "rvfi_rs1_rdata",
           "rvfi_rd_addr", "rvfi_rd_wdata", "i_arvalid", "i_araddr", "init_regs_x1"]
names = sys.argv[2:] or DEFAULT
ids = {}; scopes = []; want = {}
rx = re.compile(r"(?:^|\.)(?:wrapper|dut)\.(%s)$" % "|".join(re.escape(n) for n in names))
vals = {}; rows = []; t = None
def hexv(v):
    if re.fullmatch(r"[01]+", v): return format(int(v, 2), "x")
    return v
with open(sys.argv[1]) as f:
    for line in f:
        line = line.strip()
        if line.startswith("$scope"): scopes.append(line.split()[2])
        elif line.startswith("$upscope"): scopes.pop()
        elif line.startswith("$var"):
            p = line.split(); full = ".".join(scopes) + "." + p[4]
            m = rx.search(full)
            if m: want.setdefault(p[3], m.group(1))
        elif line.startswith("#"):
            if t is not None: rows.append((t, dict(vals)))
            t = int(line[1:])
        elif line and line[0] in "01xzb" and not line.startswith("$"):
            if line[0] == "b": v, i = line[1:].split()
            else: v, i = line[0], line[1:]
            if i in want: vals[want[i]] = hexv(v)
if t is not None: rows.append((t, dict(vals)))
cols = [n for n in names if n in set(want.values())]
print("signals found:", ", ".join(cols) or "NONE (check names)")
print("step | " + " | ".join(cols))
for k, (tm, v) in enumerate(rows):
    print("%4d | " % k + " | ".join(v.get(c, "-") for c in cols))
