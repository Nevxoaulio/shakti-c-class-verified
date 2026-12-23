#!/usr/bin/env python3
"""Reads farm/queue.txt and prints  matrix=<json>  (and count=N) for $GITHUB_OUTPUT.
usage: plan.py [regex on job id]"""
import re, sys, json, os
flt = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] else "."
rows = []
for line in open(os.path.join(os.path.dirname(__file__), "queue.txt")):
    line = line.split("#")[0].strip()
    if not line:
        continue
    f = [x.strip() for x in line.split("|")]
    jid, core, d, par, s, m, insns = f[:7]
    mode = f[7] if len(f) > 7 else "first"
    if re.search(flt, jid):
        rows.append(dict(id=jid, core=core, dir=d, par=int(par), start=int(s), max=int(m), insns=insns.replace(",", " "), mode=mode))
print("matrix=" + json.dumps(rows))
print("count=%d" % len(rows))
