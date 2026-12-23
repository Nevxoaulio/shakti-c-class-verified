#!/usr/bin/env python3
"""Mutation test: inject a data-dependent adder bug into the FORMAL COPY (bit 0 of the sum flips when bit 40 of
both operands is set). The add check on core cclass_mut MUST fail; if it passes, the setup cannot detect bugs."""
import sys, os
p = os.path.join(sys.argv[1], "module_fn_add.v"); t = open(p).read()
old = "assign fn_add = x__h25[64:1] ;"
assert t.count(old) == 1
open(p, "w").write(t.replace(old, "assign fn_add = x__h25[64:1] ^ {63'b0, (fn_add_op1[40] & fn_add_op2[40])} ;  // INJECTED BUG"))
print("mutation injected")
