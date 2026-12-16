#!/usr/bin/env python3
"""Convert 32-bit hex or ELF to 64-bit packed code.mem."""
import argparse, subprocess

def pack(lines):
    out = []
    for i in range(0, len(lines), 2):
        lo = lines[i]
        hi = lines[i+1] if i+1 < len(lines) else "00000000"
        out.append(hi + lo)
    return out

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("input")
    ap.add_argument("--from-elf", action="store_true")
    args = ap.parse_args()
    if args.from_elf:
        raw = subprocess.check_output(
            ["riscv64-unknown-elf-objcopy", "-O", "binary", args.input, "/dev/stdout"]
        )
        pad = b"\x00"
        words = [
            f"{int.from_bytes(raw[i:i+4].ljust(4, pad), 'little'):08x}"
            for i in range(0, len(raw), 4)
        ]
    else:
        words = [
            l.strip()[-8:].zfill(8)
            for l in open(args.input)
            if l.strip() and not l.strip().startswith("@")
        ]
    print("@0")
    for w in pack(words):
        print(w)

if __name__ == "__main__":
    main()
