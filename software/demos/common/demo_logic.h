#ifndef DEMO_LOGIC_H
#define DEMO_LOGIC_H
#include <stdint.h>
int32_t metrology_rms(const int32_t *s, int n);
int32_t bms_soh_pct(int32_t v_mv, int32_t i_ma, int32_t temp_c);
int industrial_vibration_anomaly(const int32_t *acc, int n, int32_t thresh);
#endif
