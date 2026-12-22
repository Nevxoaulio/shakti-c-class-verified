#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/../.."
LOG=soc/evidence/finish_all.log
: > "$LOG"
exec > >(tee -a "$LOG") 2>&1

echo "=== Step 1: patch csr_probe.bsv and TbSoc.bsv ==="
python3 - <<'PY'
from pathlib import Path
import re

# 1a. csr_probe: soc.sbread -> soc.soc_sb.sbread
p = Path("csrbox_bsv/csr_probe.bsv")
if p.exists():
    s = p.read_text()
    if "soc.sbread." in s:
        s = s.replace("soc.sbread.", "soc.soc_sb.sbread.")
        p.write_text(s)
        print("patched csr_probe.bsv: soc.sbread -> soc.soc_sb.sbread")
    elif "soc.soc_sb.sbread." in s:
        print("csr_probe.bsv already patched")
    else:
        print("csr_probe.bsv: no soc.sbread reference found")
else:
    print("csr_probe.bsv missing")

# 1b. TbSoc: clean MISA init block + 32/64 address literals
p = Path("test_soc/c64_c32/TbSoc.bsv")
s = p.read_text()
lines = s.splitlines(True)
start = next((i for i,l in enumerate(lines) if "Bit#(XLEN) lv_misa_init" in l), None)
end = next((i for i,l in enumerate(lines) if "Reg#(Bit#(XLEN)) rg_prev_misa" in l), None)
if start is not None and end is not None and start < end:
    block = lines[start:end]
    new = []
    seen63 = seen31 = False
    for l in block:
        if "lv_misa_init[63:62]" in l:
            if not seen63:
                new.append("`ifdef RV64\n")
                new.append("  lv_misa_init[63:62] = 2'b10;\n")
                new.append("`endif\n")
                seen63 = True
            continue
        if "lv_misa_init[31:30]" in l:
            if not seen31:
                new.append("`ifdef RV32\n")
                new.append("  lv_misa_init[31:30] = 2'b01;\n")
                new.append("`endif\n")
                seen31 = True
            continue
        if l.strip() in ("`ifdef RV64", "`ifdef RV32", "`endif"):
            continue
        new.append(l)
    if not seen63:
        new.insert(1, "`ifdef RV64\n  lv_misa_init[63:62] = 2'b10;\n`endif\n")
    if not seen31:
        new.insert(1, "`ifdef RV32\n  lv_misa_init[31:30] = 2'b01;\n`endif\n")
    lines[start:end] = new
    s = "".join(lines)
    print("patched TbSoc.bsv MISA init block cleanly")

s = s.replace("d.address == 64'h0000000080001000", "d.address[31:0] == 32'h80001000")
s = s.replace("d.address == 64'h0000000080002000", "d.address[31:0] == 32'h80002000")
# catch remaining 64'h tohost literals
s = s.replace("64'h0000000080001000", "32'h80001000").replace("64'h0000000080002000", "32'h80002000")
p.write_text(s)
print("patched TbSoc.bsv tohost address comparisons")
PY

echo "=== Step 2: build C32 RV32 ==="
make -j1 generate_verilog 2>&1 || { echo "BUILD_FAIL_GENERATE"; exit 1; }
make -j1 link_verilator 2>&1 || { echo "BUILD_FAIL_LINK"; exit 1; }
cp -f obj_dir/VmkTbSoc obj_dir/VmkTbSoc_rv32
ls -la obj_dir/VmkTbSoc_rv32

echo "=== Step 3: RV32 boot files ==="
mkdir -p bin
echo "XLEN=32" > boot/Makefile.inc
make generate_boot_files 2>/dev/null || true
if [ ! -f boot/boot.hex ] && [ -d boot ]; then
  (cd boot && make clean >/dev/null 2>&1; make 2>&1) || true
fi
if [ -f boot/boot.hex ]; then
  awk '{print substr($0,1,8)}' boot/boot.hex > bin/boot.MSB
  cp bin/boot.MSB bin/boot.LSB
  python3 - <<'PY'
for x in ('bin/boot.LSB','bin/boot.MSB'):
    try:
        lines=open(x).readlines()
        if len(lines)<8192:
            open(x,'a').write('00000000\n'*(8192-len(lines)))
    except FileNotFoundError: pass
PY
  cp bin/boot.MSB bin/boot.LSB .
  echo "RV32 boot files generated"
else
  echo "WARN: boot/boot.hex not generated; using existing boot.LSB/MSB"
fi

echo "=== Step 4: minimal RV32 test + Spike diff (P4.5) ==="
mkdir -p compliance/act-rv32/evidence
cat > compliance/act-rv32/test_rv32_min.S <<'EOF'
.section .text.init
.globl _start
_start:
    li t0, 0x80001000
    li t1, 1
    sw t1, 0(t0)
1:  j 1b
