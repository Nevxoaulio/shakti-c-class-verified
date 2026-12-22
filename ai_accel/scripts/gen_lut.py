import math, pathlib
root = pathlib.Path(__file__).resolve().parents[2]
out = root / "ai_accel/rtl/activation_lut.mem"
lines = []
for idx in range(256):
    s8 = idx if idx < 128 else idx - 256
    x = s8 * 256
    sig = 1.0 / (1.0 + math.exp(-x / 32768.0))
    q = int(round(sig * 32767))
    q = max(0, min(32767, q))
    lines.append(f"{q:04x}")
out.write_text("\n".join(lines) + "\n")
print("wrote", out, len(lines))
