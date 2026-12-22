import random, pathlib
random.seed(42)
root = pathlib.Path(__file__).resolve().parents[2]
mdir = root / "ai_accel/models"
mdir.mkdir(parents=True, exist_ok=True)
lut = [int(l.strip(), 16) for l in (root/"ai_accel/rtl/activation_lut.mem").read_text().splitlines() if l.strip()]

def q15(v):
    return max(-32768, min(32767, int(round(v))))

# small weights so dot products don't saturate
w1 = [q15(random.randint(-2000, 2000)) for _ in range(64)]
b1 = [q15(random.randint(-1000, 1000)) for _ in range(8)]
w2 = [q15(random.randint(-2000, 2000)) for _ in range(8)]
b2 = q15(random.randint(-1000, 1000))
inp = [q15(random.randint(-8000, 8000)) for _ in range(8)]

def sat16(x):
    return max(-32768, min(32767, x))

hid = []
for g in range(8):
    acc = sum(inp[l] * w1[g*8+l] for l in range(8)) + b1[g]
    t = sat16(acc)
    hid.append(t if t > 0 else 0)

acc2 = sum(hid[l] * w2[l] for l in range(8)) + b2
t2 = sat16(acc2)
idx = (t2 >> 8) & 0xFF
out = lut[idx]

def wr(name, vals):
    (mdir/name).write_text("\n".join(f"{v & 0xFFFFFFFF:08x}" for v in vals) + "\n")

wr("w1.hex", w1)
wr("b1.hex", b1)
wr("w2.hex", w2)
wr("b2.hex", [b2])
wr("in.hex", inp)
(mdir/"expected.txt").write_text(f"{out & 0xFFFF:04x}\n")
(mdir/"params.txt").write_text(
    f"w1={w1}\nb1={b1}\nw2={w2}\nb2={b2}\ninp={inp}\nhid={hid}\nt2={t2}\nout={out}\n")
print("expected out_q =", out, hex(out & 0xFFFF))
