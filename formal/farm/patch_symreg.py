#!/usr/bin/env python3
"""Formal-only copy patch: thread an 'init_regs' port (x1..x31 initial values, 1984 bit)
from the RVFI wrapper through mkccore_axi4 -> mkriscv -> mkstage2 -> mkregisterfile(stub).
Operates on a hw_nobram directory that holds REAL files (not symlinks). Every edit must
match exactly once, otherwise the script aborts (so a changed RTL never gets patched silently).
usage: patch_symreg.py <hw_nobram dir>"""
import re, sys, os

d = sys.argv[1]

def patch(fname, edits):
    p = os.path.join(d, fname)
    assert os.path.isfile(p) and not os.path.islink(p), "%s must be a real file" % p
    t = open(p).read()
    for pat, new in edits:
        t, n = re.subn(pat, lambda m, new=new: new, t)
        assert n == 1, "%s: expected exactly 1 match, got %d for: %s" % (fname, n, pat)
    open(p, "w").write(t)

DECL = "  input  [1983 : 0] init_regs;\n"

# module header: add the port first in the list; declaration before the first 'input  CLK;'
def header(mod):
    return (r"(?m)^module %s\(" % mod, "module %s(init_regs,\n\t\t" % mod)
CLKDECL = (r"(?m)^  input  CLK;\n", DECL + "  input  CLK;\n")

patch("mkstage2.v", [
    header("mkstage2"), CLKDECL,
    (r"mkregisterfile #\(\.hartid\(hartid\)\) registerfile\(", "mkregisterfile #(.hartid(hartid)) registerfile(.init_regs(init_regs),\n\t\t\t\t\t\t "),
])
patch("mkriscv.v", [
    header("mkriscv"), CLKDECL,
    (r"mkstage2 #\(\.hartid\(hartid\)\) stage2\(", "mkstage2 #(.hartid(hartid)) stage2(.init_regs(init_regs),\n\t\t\t\t     "),
])
patch("mkccore_axi4.v", [
    header("mkccore_axi4"), CLKDECL,
    (r"mkriscv #\(\.hartid\(hartid\)\) riscv\(", "mkriscv #(.hartid(hartid)) riscv(.init_regs(init_regs),\n\t\t\t\t   "),
])
print("symreg patch applied to", d)
