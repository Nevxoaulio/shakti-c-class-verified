#ifndef AI_ACCEL_H
#define AI_ACCEL_H
#include <stdint.h>
#define AI_ACCEL_BASE 0x00100000u
#define AI_REG(off) (*(volatile uint32_t *)(AI_ACCEL_BASE + (off)))
#define AI_CTRL        AI_REG(0x00)
#define AI_STATUS      AI_REG(0x04)
#define AI_CFG_MODE    AI_REG(0x08)
#define AI_CFG_LAYERS  AI_REG(0x0C)
#define AI_WEIGHT_BASE AI_REG(0x10)
#define AI_INPUT_BASE  AI_REG(0x14)
#define AI_OUTPUT_BASE AI_REG(0x18)
#define AI_WEIGHT_LEN  AI_REG(0x1C)
#define AI_INPUT_LEN   AI_REG(0x20)
#define AI_OUTPUT_LEN  AI_REG(0x24)
#define AI_MAC_COUNT   AI_REG(0x28)
#define AI_CYCLE_COUNT AI_REG(0x2C)
#define AI_PERF_GOPS   AI_REG(0x30)
static inline void ai_accel_start(void) { AI_CTRL = 1u; }
static inline int ai_accel_wait_done(void) {
    for (int i = 0; i < 1000000; i++) { if (AI_STATUS & 2u) return 0; }
    return -1;
}
#endif
