#!/usr/bin/env python3
import re, pathlib, sys
root = pathlib.Path(__file__).resolve().parents[2]
p = root / "soc" / "PROGRESS.md"
if not p.exists():
    sys.exit(f"missing {p}")
phase = None
order, phases = [], {}
for line in p.read_text().splitlines():
    m = re.match(r"^##\s+(Phase\s+\d+[^\n]*)", line)
    if m:
        phase = m.group(1).strip()
        if phase not in phases:
            phases[phase] = [0, 0]
            order.append(phase)
        continue
    if phase is None:
        continue
    if re.match(r"^- \[x\]", line):
        phases[phase][0] += 1; phases[phase][1] += 1
    elif re.match(r"^- \[ \]", line):
        phases[phase][1] += 1
tot_d = sum(v[0] for v in phases.values())
tot_t = sum(v[1] for v in phases.values())
print(f"{'Phase':<45}{'done/total':>12}  {'pct':>6}  bar")
for ph in order:
    d, t = phases[ph]
    pct = (d / t * 100) if t else 0.0
    n = int(pct / 5)
    print(f"{ph:<45}{d:>5}/{t:<6}{pct:>7.1f}%  [{'#'*n}{'-'*(20-n)}]")
pct = (tot_d / tot_t * 100) if tot_t else 0.0
print("-" * 100)
print(f"{'TOTAL':<45}{tot_d:>5}/{tot_t:<6}{pct:>7.1f}%")
if pct < 100:
    print("\nNext open items:")
    shown = 0
    for line in p.read_text().splitlines():
        if re.match(r"^- \[ \]", line):
            print("  " + line)
            shown += 1
            if shown >= 5:
                break
