#include "demo_logic.h"
int32_t metrology_rms(const int32_t *s, int n) {
  if (n <= 0) return 0;
  long long sum = 0;
  for (int i = 0; i < n; i++) sum += (long long)s[i] * s[i];
  long long avg = sum / n;
  if (avg == 0) return 0;
  long long x = avg, y = (x + 1) / 2;
  while (y < x) { x = y; y = (x + avg / x) / 2; }
  return (int32_t)x;
}
int32_t bms_soh_pct(int32_t v_mv, int32_t i_ma, int32_t temp_c) {
  int32_t pct = (v_mv - 3000) * 100 / 1200;
  if (i_ma > 0) pct -= i_ma / 1000;
  if (temp_c > 45) pct -= (temp_c - 45) * 2;
  if (temp_c < 0) pct -= (-temp_c);
  if (pct < 0) pct = 0;
  if (pct > 100) pct = 100;
  return pct;
}
int industrial_vibration_anomaly(const int32_t *acc, int n, int32_t thresh) {
  int cnt = 0;
  for (int i = 0; i < n; i++) {
    int32_t v = acc[i] < 0 ? -acc[i] : acc[i];
    if (v > thresh) cnt++;
  }
  return (cnt > n / 4) ? 1 : 0;
}
