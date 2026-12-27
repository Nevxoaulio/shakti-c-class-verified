#include <stdio.h>
#include "../demos/common/demo_logic.h"
int main(void) {
  int32_t samples[8] = {100, -100, 100, -100, 100, -100, 100, -100};
  int32_t rms = metrology_rms(samples, 8);
  int soh = bms_soh_pct(3900, 1000, 25);
  int32_t acc[8] = {0, 1, 50, 50, 50, 1, 0, 1};
  int anom = industrial_vibration_anomaly(acc, 8, 20);
  printf("rms=%d soh=%d anom=%d\n", (int)rms, soh, anom);
  if (rms > 0 && soh > 0 && anom == 1) { printf("HOST_TEST_PASS\n"); return 0; }
  printf("HOST_TEST_FAIL\n"); return 1;
}
