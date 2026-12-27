#include "coremark.h"
#include "core_portme.h"

#if VALIDATION_RUN
volatile ee_s32 seed1_volatile = 0x3415;
volatile ee_s32 seed2_volatile = 0x3415;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PERFORMANCE_RUN
volatile ee_s32 seed1_volatile = 0x0;
volatile ee_s32 seed2_volatile = 0x0;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PROFILE_RUN
volatile ee_s32 seed1_volatile = 0x8;
volatile ee_s32 seed2_volatile = 0x8;
volatile ee_s32 seed3_volatile = 0x8;
#endif
volatile ee_s32 seed4_volatile = ITERATIONS;
volatile ee_s32 seed5_volatile = 0;

/* ---- Shakti C-Class platform constants (from Soc.defines + uart.defines) ---- */
#define UART_BASE        0x11300UL
#define UART_TX_OFFSET   0x04
#define UART_STAT_OFFSET 0x0C

/* Fixed-address RAM log: avoids symbol lookup + DCE issues.
   Writes to 0x80100000 (1 MB into RAM, well past the stack at 0x80044000). */
#define LOG_BUF_ADDR 0x80100000UL
#define LOG_BUF_SIZE 8192

void uart_send_char(char c)
{
    static volatile uint32_t idx = 0;
    if (idx < LOG_BUF_SIZE) {
        *((volatile uint8_t *)(LOG_BUF_ADDR + idx)) = (uint8_t)c;
        idx++;
    }
}


/* ---- Timing: read mcycle CSR directly (no Zicntr pseudo needed) ---- */
static inline uint64_t read_mcycle(void)
{
    uint64_t v;
    __asm__ volatile ("csrr %0, mcycle" : "=r"(v));
    return v;
}

CORETIMETYPE barebones_clock(void)
{
    return (CORETIMETYPE)read_mcycle();
}

#define GETMYTIME(_t)              (*_t = barebones_clock())
#define MYTIMEDIFF(fin, ini)       ((fin) - (ini))
#define TIMER_RES_DIVIDER          1
#define SAMPLE_TIME_IMPLEMENTATION 1

/* EE_TICKS_PER_SEC = 1e6 so that CoreMark's printed "Iterations/Sec"
 * and "CoreMark 1.0" lines equal CoreMark/MHz directly.
 * (Simulated cycle count, not wall-clock; documented in README.) */
#define EE_TICKS_PER_SEC 1000000

static CORETIMETYPE start_time_val, stop_time_val;

void start_time(void) { GETMYTIME(&start_time_val); }
void stop_time(void)  { GETMYTIME(&stop_time_val); }

CORE_TICKS get_time(void)
{
    CORE_TICKS elapsed = (CORE_TICKS)(MYTIMEDIFF(stop_time_val, start_time_val));
    return elapsed;
}

secs_ret time_in_secs(CORE_TICKS ticks)
{
    secs_ret retval = ((secs_ret)ticks) / (secs_ret)EE_TICKS_PER_SEC;
    return retval;
}

ee_u32 default_num_contexts = 1;

void portable_init(core_portable *p, int *argc, char *argv[])
{
    (void)argc; (void)argv;
    if (sizeof(ee_ptr_int) != sizeof(ee_u8 *)) {
        ee_printf("ERROR: ee_ptr_int cannot hold a pointer\n");
    }
    if (sizeof(ee_u32) != 4) {
        ee_printf("ERROR: ee_u32 must be 4 bytes\n");
    }
    p->portable_id = 1;
}

void portable_fini(core_portable *p)
{
    p->portable_id = 0;
}
