#include "ai_accel.h"
int ai_accel_run(uint32_t wbase, uint32_t ibase, uint32_t obase) {
    AI_WEIGHT_BASE = wbase;
    AI_INPUT_BASE = ibase;
    AI_OUTPUT_BASE = obase;
    ai_accel_start();
    return ai_accel_wait_done();
}
