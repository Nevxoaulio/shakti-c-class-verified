#!/usr/bin/env python3
import re, sys, pathlib
root = pathlib.Path(__file__).resolve().parents[2]
p = root / "soc" / "PROGRESS.md"
args = sys.argv[1:]
if not args:
    sys.exit("usage: tick.py <ID>...   |   tick.py --untick <ID>...")
untick = False
if args[0] == "--untick":
    untick = True; args = args[1:]
if not args:
    sys.exit("no IDs given")
mark = " " if untick else "x"
text = p.read_text()
hit = 0
for i in args:
    pat = re.compile(rf"^(- \[)( |x)(\]\s+{re.escape(i)}\b)", re.M)
    text, n = pat.subn(lambda m: m.group(1) + mark + m.group(3), text)
    hit += n
if not hit:
    sys.exit(f"no matching IDs: {', '.join(args)}")
p.write_text(text)
print(f"{'unticked' if untick else 'ticked'} {hit} item(s): {', '.join(args)}")
