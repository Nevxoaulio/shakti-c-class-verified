#!/usr/bin/env python3
"""
compare_spike.py
Compare Spike --log-commits output against C-Class rtl.dump.

Both files are in Spike single-line commit format:
  core <hart>: <priv> 0x<pc> (0x<instr>) [rd val] [mem addr [data]]

Usage:
    python3 scripts/compare_spike.py <spike.log> <rtl.dump>
        [--min-pc 0x80000000]
        [--max-commits N]
        [--stop-at-tohost]
"""

import argparse
import re
import sys
from dataclasses import dataclass
from typing import List, Optional

LINE_RE = re.compile(
    r"core\s+(?P<hart>\d+):\s+(?P<priv>\d)\s+"
    r"0x(?P<pc>[0-9a-fA-F]+)\s+"
    r"\(0x(?P<instr>[0-9a-fA-F]+)\)"
    r"(?:\s+(?P<rd_field>(?!mem\b)[A-Za-z0-9_]+)\s+0x(?P<val>[0-9a-fA-F]+))?"
    r"(?:\s+mem\s+0x(?P<mem_addr>[0-9a-fA-F]+)"
    r"(?:\s+0x(?P<mem_data>[0-9a-fA-F]+))?)?"
)

TOHOST_ADDRS = {0x80001000}

@dataclass
class Commit:
    pc: int
    instr: int
    rd_field: Optional[str] = None
    rd_val: Optional[int] = None
    mem_addr: Optional[int] = None
    mem_data: Optional[int] = None

def is_xreg(f: Optional[str]) -> bool:
    return bool(f) and f.startswith("x") and f[1:].isdigit()

def parse(path: str, min_pc: int, stop_at_tohost: bool) -> List[Commit]:
    out = []
    with open(path) as f:
        for line in f:
            m = LINE_RE.search(line)
            if not m:
                continue
            pc = int(m.group("pc"), 16)
            if pc < min_pc:
                continue
            mem_addr = int(m.group("mem_addr"), 16) if m.group("mem_addr") else None
            mem_data = int(m.group("mem_data"), 16) if m.group("mem_data") else None
            out.append(Commit(
                pc=pc,
                instr=int(m.group("instr"), 16),
                rd_field=m.group("rd_field"),
                rd_val=int(m.group("val"), 16) if m.group("val") else None,
                mem_addr=mem_addr,
                mem_data=mem_data,
            ))
            if stop_at_tohost and mem_addr in TOHOST_ADDRS and mem_data == 1:
                break
    return out

def compare(spike: List[Commit], rtl: List[Commit]) -> int:
    mismatches = 0
    i = j = 0
    while i < len(spike) and j < len(rtl):
        s, r = spike[i], rtl[j]
        if s.pc != r.pc:
            if s.pc < r.pc:
                print(f"SPIKE-ONLY @0x{s.pc:x}: instr=0x{s.instr:08x}")
                i += 1
            else:
                print(f"RTL-ONLY   @0x{r.pc:x}: instr=0x{r.instr:08x}")
                j += 1
            mismatches += 1
            continue

        if s.instr != r.instr:
            print(f"INSTR MISMATCH @0x{s.pc:x}: "
                  f"spike=0x{s.instr:08x} rtl=0x{r.instr:08x}")
            mismatches += 1

        if is_xreg(s.rd_field) and s.rd_field != "x0":
            if is_xreg(r.rd_field) and r.rd_field != "x0":
                if s.rd_field != r.rd_field or s.rd_val != r.rd_val:
                    print(f"REG MISMATCH @0x{s.pc:x}: "
                          f"spike={s.rd_field}=0x{s.rd_val:x} "
                          f"rtl={r.rd_field}=0x{r.rd_val:x}")
                    mismatches += 1
            else:
                print(f"REG MISSING on RTL @0x{s.pc:x}: "
                      f"spike={s.rd_field}=0x{s.rd_val:x} rtl_rd={r.rd_field}")

        if s.mem_addr is not None and r.mem_addr is not None:
            if s.mem_addr != r.mem_addr:
                print(f"MEM MISMATCH @0x{s.pc:x}: "
                      f"spike=0x{s.mem_addr:x} rtl=0x{r.mem_addr:x}")
                mismatches += 1

        i += 1
        j += 1

    if i < len(spike) or j < len(rtl):
        print(f"TRACE LENGTH MISMATCH: "
              f"spike_remaining={len(spike)-i} rtl_remaining={len(rtl)-j}")
        mismatches += 1

    return mismatches

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("spike_log")
    ap.add_argument("rtl_dump")
    ap.add_argument("--min-pc", default="0x80000000")
    ap.add_argument("--max-commits", type=int, default=None,
                    help="limit comparison to first N commits of each trace")
    ap.add_argument("--stop-at-tohost", action="store_true",
                    help="stop parsing each trace at first tohost=1 write")
    ap.add_argument("--tohost-addr", type=lambda v: int(v, 0), default=None,
                    help="tohost address for --stop-at-tohost (default 0x80001000)")
    args = ap.parse_args()
    if args.tohost_addr is not None:
        TOHOST_ADDRS.clear()
        TOHOST_ADDRS.add(args.tohost_addr)

    min_pc = int(args.min_pc, 16)
    s = parse(args.spike_log, min_pc, args.stop_at_tohost)
    r = parse(args.rtl_dump, min_pc, args.stop_at_tohost)

    if args.max_commits:
        s = s[:args.max_commits]
        r = r[:args.max_commits]

    print(f"Spike commits (pc>=0x{min_pc:x}): {len(s)}")
    print(f"RTL   commits (pc>=0x{min_pc:x}): {len(r)}")

    mm = compare(s, r)
    if mm == 0:
        print("✅ TRACE MATCH")
        sys.exit(0)
    print(f"❌ {mm} MISMATCH(ES)")
    sys.exit(1)

if __name__ == "__main__":
    main()
