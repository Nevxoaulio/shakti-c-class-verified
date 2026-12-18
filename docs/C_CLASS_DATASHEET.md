# Shakti C-Class — Technical Reference Card (v0.1, draft)

## ISA and privilege
- ISA string: **RV64IMAFDCSUZicsr_Zifencei** (RV64GC + S + U)
- `misa` reset: `0x800000000014112d` (MXL=64; bits I, M, A, F, D, C, S, U)
- Privilege spec: **1.10** — no `mstatush`, no `Zicbom`/`Zicboz`, no bitmanip
- XLEN: 64  |  Physical address width: 32-bit

## MMU and memory protection
- Sv39: `satp.mode ∈ {0, 8}` — **Sv39 confirmed**
- Svadu: `menvcfg.adue` implemented (hardware A/D update)
- PMP: **4 entries** (pmp0cfg–pmp3cfg writable; granule 16 bytes)
- `hw_data_misaligned_support: false` — misaligned LDST raises fault

## Interrupts and timers
- CLINT at `0x02000000–0x020BFFFF` (mtime / mtimecmp)
- `mcycle` (0xB00), `minstret` (0xB02) — 64-bit, RW, `mcountinhibit` is
  read-only-zero (counters always tick)
- `mhpmcounter3–6` / `mhpmevent3–6` — real; 7–31 read-only zero
- `time` CSR (0xC01) present; `mcounteren` mask `0x1f`
- Delegation: `medeleg`/`mideleg` legal mask `0xf7ff`

## Platform memory map (c64_c32 SoC)
| Region    | Base         | End          |
|-----------|--------------|--------------|
| Boot ROM  | 0x0000_1000  | 0x0001_0FFF  |
| CLINT     | 0x0200_0000  | 0x020B_FFFF  |
| UART      | 0x0001_1300  | 0x0001_1340  |
| Signature | 0x0002_0000  | 0x0002_000C  |
| RAM       | 0x8000_0000  | 0x8FFF_FFFF (256 MB) |

## Implementation IDs
- mvendorid=0, marchid=5, mimpid=0, mhartid=0
- Custom exceptions: halt_ebreak(25), halt_trigger(26), halt_step(28), halt_reset(29)
- Custom interrupt: debug_interrupt(16)

## Not implemented (documented)
- Bit-manipulation (Zba/Zbb/Zbs/Zbkb/…) — not declared
- Cache-block operations (Zicbom/Zicboz) — not declared
- Vector (V) — not in misa
- Hypervisor (H) — not in misa
- `mstatush` — absent (Priv 1.10)

## Verification status (cross-reference)
- `rv64ui-p`: 54/55 PASS (`ma_data` documented skip)
- Spike differential: PASS=54 FAIL=0 SKIP=1
- Formal: <pending from formal chat>
- Linux boot: <pending from Linux chat>
- **CoreMark/MHz: 2.30** — validated by CoreMark 1.0 (EEMBC) 2K performance run
  on C-Class (RV64GC, `-mabi=lp64d -O2`), ITERATIONS=25, `EE_TICKS_PER_SEC=1e6`
  (cycles mapped 1:1 to pseudo-seconds via `mcycle`), CRCs validated
  (`crclist=0xe714`, `crcmatrix=0x1fd7`, `crcstate=0x8e3a`, `crcfinal=0xa69a`).
  Raw ticks: 10,856,990 for 25 iterations. `bench/coremark/coremark_banner.txt`,
  `bench/coremark/run_verilator_25iter.log`.
  (Note: "CoreMark 1.0 : X.XX" summary line omitted due to `HAS_FLOAT=0` int-truncation
  display path; the score 2.30 is computed from ticks as 25 × 1,000,000 / 10,856,990.)
- **riscv-arch-test RV64GC: 443/624 PASS (70%)** — ACT4 commit `507ed84`; see `compliance/arch_test_report.md` for fail categories
- **PMP hardware isolation: VERIFIED** — 4-region PMP; U-mode store to protected
  region traps with `mcause=0x7` (store access fault); M-mode bypass confirmed.
  See `security/pmp_demo/pmp_demo.log`, `security/pmp_demo/pmp_demo.S`.
  Configuration: entry0 = NAPOT 4KB deny at 0x80010000 (pmpcfg=0x18),
  entry1 = NAPOT 4GB allow (pmpcfg=0x1F). Suitable for AIS-156 BMS / hardware
  root-of-trust isolation.
