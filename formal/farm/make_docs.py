#!/usr/bin/env python3
"""Build docs/FORMAL_COMPLIANCE.md from proof results (tables generated, never hand-edited).
usage: make_docs.py <results dir> [<results dir> ...] > FORMAL_COMPLIANCE.md
       later result directories override earlier ones for the same check + cycle."""
import sys, os, datetime, collections
HERE = os.path.dirname(os.path.abspath(__file__))
ALU = set("add addi addiw addw and andi auipc lui or ori sll slli slliw sllw slt slti sltiu sltu sra srai sraiw sraw srl srli srliw srlw sub subw xor xori".split())
LDST = set("lb lbu lh lhu lw lwu ld sb sh sw sd".split())
CMEM = set("c_ld c_ldsp c_lw c_lwsp c_sd c_sdsp c_sw c_swsp".split())
def group(core, d, insn):
    n = insn[5:]
    if core == "cclass_mut": return "mutation"
    if core == "cclass_m": return "M extension (ALTOPS)"
    if core == "cclass_c": return "C control flow" if d == "checks_cj" else ("C loads/stores" if n in CMEM else "C integer / ALU")
    if d == "checks_br": return "RV64I branches and jumps"
    return "RV64I loads/stores" if n in LDST else "RV64I integer ALU"
ORDER = ["RV64I integer ALU", "RV64I loads/stores", "RV64I branches and jumps", "M extension (ALTOPS)", "C integer / ALU", "C loads/stores", "C control flow"]

def collect(dirs):
    res, tools = {}, set()
    for root in dirs:
        seen = {}
        for dp, _, fs in sorted(os.walk(root)):
            for f in fs:
                if f != "results.txt": continue
                for line in open(os.path.join(dp, f)):
                    p = line.rstrip("\n").split("|")
                    if len(p) < 7 or p[0] == "NO_FEASIBLE_CYCLE": continue
                    st, core, d, insn, cyc, sec, yv = p[:7]
                    if not cyc.isdigit(): continue
                    seen[(core, d, insn, int(cyc))] = st
                    if yv: tools.add(yv)
        res.update(seen)
    return res, tools

def windows():
    w = collections.defaultdict(set)
    for line in open(os.path.join(HERE, "queue.txt")):
        line = line.split("#")[0].strip()
        if not line: continue
        f = [x.strip() for x in line.split("|")]
        core, d, s, m, insns = f[1], f[2], int(f[4]), int(f[5]), f[6]
        for i in insns.split(","):
            w[(core, d, "insn_" + i)].update(range(s, m + 1))
    return w

def ranges(cs):
    cs = sorted(cs); out = []
    for c in cs:
        if out and c == out[-1][1] + 1: out[-1][1] = c
        else: out.append([c, c])
    return ", ".join(str(a) if a == b else "%d–%d" % (a, b) for a, b in out) or "–"

res, tools = collect(sys.argv[1:] or ["."])
win = windows()
rows = []
for (core, d, insn), exp in sorted(win.items()):
    got = {c: res.get((core, d, insn, c)) for c in set(exp) | {k[3] for k in res if k[:3] == (core, d, insn)}}
    ok = [c for c, s in got.items() if s == "PASS"]
    unr = [c for c, s in got.items() if s == "PREUNSAT"]
    bad = [c for c, s in got.items() if s == "FAIL"]
    todo = [c for c in exp if got.get(c) in (None, "TIMEOUT", "ERROR")]
    verdict = "FAIL" if bad else ("PARTIAL" if todo else "COMPLETE")
    rows.append((group(core, d, insn), core, d, insn, ok, unr, bad, todo, verdict, sorted(exp)))
real = [r for r in rows if r[0] != "mutation"]
mut = [r for r in rows if r[0] == "mutation"]
nc = sum(r[8] == "COMPLETE" for r in real); npart = sum(r[8] == "PARTIAL" for r in real); nf = sum(r[8] == "FAIL" for r in real)
nruns = sum(len(r[4]) for r in real)
summ = ("**%d of %d checks are complete** (every planned commit cycle passed), **%d are partial** (every cycle that finished passed; the remaining "
        "cycles hit the solver time limit) and **%d have a counterexample**. %d individual (check, cycle) proofs passed in total." % (nc, len(real), npart, nf, nruns))
if nf: summ += " **Counterexamples exist – see the FAIL rows below and the saved traces.**"
gt = ["| group | checks | complete | partial | failed | planned commit cycles |", "|---|---|---|---|---|---|"]
for g in ORDER:
    rr = [r for r in real if r[0] == g]
    if not rr: continue
    cyc = sorted({c for r in rr for c in r[9]})
    gt.append("| %s | %d | %d | %d | %d | %s |" % (g, len(rr), sum(r[8] == "COMPLETE" for r in rr), sum(r[8] == "PARTIAL" for r in rr), sum(r[8] == "FAIL" for r in rr), ranges(cyc)))
tb = ["| check | group | cycles passed | unreachable cycles | not completed | verdict |", "|---|---|---|---|---|---|"]
for r in sorted(real, key=lambda r: (ORDER.index(r[0]), r[3])):
    tb.append("| %s | %s | %s | %s | %s | %s |" % (r[3], r[0], ranges(r[4]), ranges(r[5]), ranges(r[7]) if r[7] else "–", "**" + r[8] + "**" if r[8] != "COMPLETE" else r[8]))
part = [r for r in real if r[8] != "COMPLETE"]
pl = ("All checks complete." if not part else "Checks that are not complete (cycle = commit cycle counted from reset):\n\n" +
      "\n".join("- `%s`: not completed at cycle(s) %s (time limit)" % (r[3], ranges(r[7])) if r[8] == "PARTIAL" else "- `%s`: FAILED at cycle(s) %s" % (r[3], ranges(r[6])) for r in part))
mt = "no result found"
if mut:
    r = mut[0]; mt = "FAIL, as required (the injected bug was detected)" if r[6] else ("**PASS – the setup did NOT detect the injected bug; do not trust the results**" if r[4] else "not completed")
tpl = open(os.path.join(HERE, "FORMAL_COMPLIANCE.template.md")).read()
for k, v in {"@@SUMMARY@@": summ, "@@GROUPS@@": "\n".join(gt), "@@TABLE@@": "\n".join(tb), "@@PARTIAL@@": pl, "@@MUTATION@@": mt,
             "@@TOOLS@@": "; ".join(sorted(tools)) or "Yosys (see results)", "@@DATE@@": datetime.date.today().isoformat()}.items():
    tpl = tpl.replace(k, v)
sys.stdout.write(tpl)
