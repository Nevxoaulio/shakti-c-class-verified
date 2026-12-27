#!/usr/bin/env python3
"""Aggregate results.txt files into markdown: one row per check, every cycle listed.
usage: report.py <dir> [<dir> ...]   (several run directories: a LATER directory overrides an earlier one for the same check+cycle)"""
import sys, os, collections
roots = sys.argv[1:] or ["."]
last = collections.OrderedDict(); tools = set()
for root in roots:
    seen = {}
    for dp, _, fs in sorted(os.walk(root)):
        for f in fs:
            if f != "results.txt": continue
            for line in open(os.path.join(dp, f)):
                p = line.rstrip("\n").split("|")
                if len(p) < 7: continue
                st, core, d, insn, cyc, sec, yv = p[:7]
                seen[(core, d, insn, cyc)] = (st, int(sec or 0)); tools.add(yv)
    last.update(seen)          # later run directories override earlier ones
att = collections.OrderedDict()
for (core, d, insn, cyc), (st, sec) in last.items():
    att.setdefault((core, d, insn), []).append((st, cyc, sec))
cc = collections.Counter(); rows = []; chk = collections.Counter()
for (core, d, insn), a in sorted(att.items()):
    real = [x for x in a if x[0] not in ("PREUNSAT", "NO_FEASIBLE_CYCLE")]
    pre = sorted({int(x[1]) for x in a if x[0] == "PREUNSAT"})
    for x in real: cc[(core == "cclass_mut", x[0])] += 1
    if not real: verdict = "NO_FEASIBLE_CYCLE"
    elif any(x[0] == "FAIL" for x in real): verdict = "FAIL"
    elif any(x[0] in ("TIMEOUT", "ERROR") for x in real): verdict = "INCOMPLETE"
    else: verdict = "PASS"
    chk[(core == "cclass_mut", verdict)] += 1
    cyc = " ".join("%s:%s" % (x[1], x[0]) for x in sorted(real, key=lambda y: int(y[1])))
    rows.append((core, d, insn, verdict, cyc, ",".join(map(str, pre)), sum(x[2] for x in a)))
print("# Formal farm results\n\nTools: " + "; ".join(sorted(tools)) + "\n")
print("## Per check (all real checks, excluding the mutation test)\n\n| verdict | checks |\n|---|---|")
for (m, v), n in sorted(chk.items()):
    if not m: print("| %s | %d |" % (v, n))
print("\n## Per (check, cycle) runs\n\n| status | runs |\n|---|---|")
for (m, v), n in sorted(cc.items()):
    if not m: print("| %s | %d |" % (v, n))
for (m, v), n in sorted(chk.items()):
    if m: print("\nMutation test (injected bug, expected FAIL): **%s**" % v)
print("\n| check | core / dir | verdict | cycles checked (cycle:status) | unreachable cycles | total s |\n|---|---|---|---|---|---|")
for core, d, insn, v, cyc, pre, sec in rows:
    print("| %s | %s / %s | %s | %s | %s | %d |" % (insn, core, d, v, cyc, pre, sec))
