#!/usr/bin/env python3
"""Classify riscv-formal counterexamples (what failed, and which earlier instruction produced the register it read).
usage: cexsum.py <dir containing cex_*/ folders | trace.vcd | trace.vcd.gz> ...
Output: one line per counterexample + a grouped summary."""
import sys, os, re, gzip, collections
AMO5 = {0: "amoadd", 1: "amoswap", 2: "lr", 3: "sc", 4: "amoxor", 8: "amoor", 12: "amoand", 16: "amomin", 20: "amomax", 24: "amominu", 28: "amomaxu"}
def cls(i):
    if i & 3 != 3: return "C.q%d.f%d" % (i & 3, (i >> 13) & 7)
    op = i & 0x7f
    if op == 0x2f: return "AMO." + AMO5.get((i >> 27) & 0x1f, "?")
    if op == 0x33 and (i >> 25) == 1: return "MULDIV"
    if op == 0x3b and (i >> 25) == 1: return "MULDIV-W"
    if op == 0x73: return "CSR" if (i >> 12) & 7 else "ECALL/EBREAK/xRET"
    return {0x37: "LUI", 0x17: "AUIPC", 0x6f: "JAL", 0x67: "JALR", 0x63: "BRANCH", 0x03: "LOAD", 0x23: "STORE", 0x13: "OP-IMM",
            0x1b: "OP-IMM-W", 0x33: "OP", 0x3b: "OP-W", 0x0f: "FENCE", 0x07: "FP-LOAD", 0x27: "FP-STORE", 0x53: "FP-OP"}.get(op, "op%02x" % op)
NAMES = ["rvfi_valid", "rvfi_order", "rvfi_insn", "rvfi_rs1_addr", "rvfi_rs2_addr", "rvfi_rd_addr"]
rx = re.compile(r"(?:^|\.)wrapper\.(%s)$" % "|".join(NAMES))
def load(path):
    op = gzip.open if path.endswith(".gz") else open
    ids = {}; sc = []; vals = {}; snaps = []; t = None
    with op(path, "rt") as f:
        for line in f:
            line = line.strip()
            if line.startswith("$scope"): sc.append(line.split()[2])
            elif line.startswith("$upscope"): sc.pop()
            elif line.startswith("$var"):
                p = line.split(); m = rx.search(".".join(sc) + "." + p[4])
                if m: ids.setdefault(p[3], m.group(1))
            elif line.startswith("#"):
                if t is not None: snaps.append(dict(vals))
                t = 1
            elif line and line[0] in "01xzb" and not line.startswith("$"):
                if line[0] == "b": v, i = line[1:].split()
                else: v, i = line[0], line[1:]
                if i in ids and re.fullmatch("[01]+", v): vals[ids[i]] = int(v, 2)
    snaps.append(dict(vals)); return snaps
def analyse(path):
    seq = collections.OrderedDict()
    for s in load(path):
        if s.get("rvfi_valid") == 1: seq[s.get("rvfi_order")] = s
    rows = list(seq.values())
    if not rows: return "no committed instruction", "-", []
    last = rows[-1]; prods = []
    for nm in ("rvfi_rs1_addr", "rvfi_rs2_addr"):
        a = last.get(nm, 0)
        if a:
            for r in reversed(rows[:-1]):
                if r.get("rvfi_rd_addr") == a: prods.append("%s<-%s" % (nm[5:8], cls(r["rvfi_insn"]))); break
    return cls(last["rvfi_insn"]), (",".join(prods) or "no-producer"), [cls(r["rvfi_insn"]) for r in rows]
LINES = {176: "rd_addr", 177: "rd_wdata", 178: "pc_wdata"}
jobs = []
for a in sys.argv[1:]:
    if os.path.isfile(a): jobs.append((os.path.basename(a), a, None))
    for dp, dn, fn in os.walk(a):
        for d in dn:
            if d.startswith("cex_") and os.path.exists(os.path.join(dp, d, "trace.vcd.gz")):
                jobs.append((d[4:], os.path.join(dp, d, "trace.vcd.gz"), os.path.join(dp, d[4:] + ".log")))
cnt = collections.Counter()
for tag, vcd, log in sorted(jobs):
    what = "?"
    if log and os.path.exists(log):
        m = re.search(r"Assert failed in rvfi_testbench: rvfi_insn_check\.sv:(\d+)", open(log, errors="ignore").read())
        if m: what = LINES.get(int(m.group(1)), "line" + m.group(1))
    fail, prod, seq = analyse(vcd)
    print("%-46s assert=%-9s fail=%-10s producer: %-28s seq: %s" % (tag, what, fail, prod, " ".join(seq)))
    cnt[(what, fail if len(sys.argv) > 2 or True else "", prod)] += 1
print("\n=== grouped (count | failing assertion | failing instruction class | register producer) ===")
for (w, f, p), n in cnt.most_common(): print("%4d | %-9s | %-10s | %s" % (n, w, f, p))
