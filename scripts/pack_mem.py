#!/usr/bin/env python3
import argparse, subprocess, tempfile, os

def pack(lines):
    out = []
    for i in range(0, len(lines), 2):
        lo = lines[i]
        hi = lines[i + 1] if i + 1 < len(lines) else "00000000"
        out.append(hi + lo)
    return out

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("input")
    ap.add_argument("--from-elf", action="store_true")
    ap.add_argument("-o", "--output", default=None, help="output file (default: stdout)")
    args = ap.parse_args()

    if args.from_elf:
        tmp = tempfile.NamedTemporaryFile(delete=False)
        tmp.close()
        subprocess.check_call([
            "riscv64-unknown-elf-objcopy", "-O", "binary",
            args.input, tmp.name
        ])
        raw = open(tmp.name, "rb").read()
        os.unlink(tmp.name)
        words = []
        for i in range(0, len(raw), 4):
            chunk = raw[i:i+4]
            if len(chunk) < 4:
                chunk = chunk + b"\x00" * (4 - len(chunk))
            words.append(f"{int.from_bytes(chunk, 'little'):08x}")
    else:
        words = [
            l.strip()[-8:].zfill(8)
            for l in open(args.input)
            if l.strip() and not l.strip().startswith("@")
        ]

    f = open(args.output, "w") if args.output else None
    print("@0", file=f if f else None)
    for w in pack(words):
        print(w, file=f if f else None)
    if f: f.close()

if __name__ == "__main__":
    main()
