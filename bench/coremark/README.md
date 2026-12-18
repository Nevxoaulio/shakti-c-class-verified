# CoreMark on Shakti C-Class

## What this measures
Cycle-based CoreMark/MHz. The ELF links at `0x80000000` (RAM), UART TX is
`0x11304` (base `0x11300` + offset `0x4`), timing is `csrr %0, mcycle`
(CSR `0xB00`). The `EE_TICKS_PER_SEC` in `core_portme.c` is `1000000` so
that the CoreMark "Iterations/Sec" and "CoreMark 1.0 : X.XX" lines read
directly as CoreMark/MHz. This is a **simulated cycle count**, not a wall-
clock measurement; sim wall-time has no relationship to the core's real
frequency.

## Build and run
    bash bench/coremark/build_and_run.sh [ITERATIONS]

Default ITERATIONS=100 for a fast sanity run. Increase for the "official"
number — but note that CoreMark's own `TIME_MAX` check expects >= 10s of
"virtual" time (>= 10,000,000 pseudo-ticks at EE_TICKS_PER_SEC=1e6).
For a real CoreMark-number claim, raise ITERATIONS accordingly; the
simulated run will take minutes.

## Output expected
Look for:
    CoreMark Size    : 666
    Total ticks      : <cycles>
    Total time (secs): <cycles / 1e6>      # NOT wall-clock; see above
    Iterations/Sec   : <CoreMark/MHz>
    ...
    CoreMark 1.0 : <CoreMark/MHz> / GCC... -march=rv64gc -mabi=lp64d -O2 / STATIC

## Files
- `core_portme.c/.h` — port from CoreMark `barebones/` to C-Class
  (UART TX hook, mcycle timing, MEM_STATIC allocation)
- `start.S` — `_start`: stack pointer, BSS zero, call main, tohost halt
- `link.ld` — RAM at 0x80000000, `.tohost` symbol, 256 KB stack
- `build_and_run.sh` — stage port into `~/coremark/port_ccalss/`, compile,
  pack into `code.mem`, run `/tmp/sim`

## Caveats
- `ITERATIONS=100` is not the official run rule. Only the *ratio*
  cycles/iteration matters for CoreMark/MHz; the rule's 10-second minimum
  is a wall-clock sanity check that is not meaningfully satisfied under
  simulation.
- `ee_printf` (from `~/coremark/barebones/ee_printf.c`) calls `uart_send_char`
  defined in `core_portme.c`.
- No FP is used (`HAS_FLOAT=0`); the RV64GC toolchain uses lp64d ABI but the
  CoreMark workload is pure integer.
