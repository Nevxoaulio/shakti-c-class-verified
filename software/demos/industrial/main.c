#include "../../drivers/uart.h"
#include "../common/demo_logic.h"
int main(void) {
  uart_init();
  int32_t acc[8] = {0, 1, 50, 50, 50, 1, 0, 1};
  int anom = industrial_vibration_anomaly(acc, 8, 20);
  uart_puts("INDUSTRIAL_DEMO\n");
  (void)anom;
  for (;;) { }
  return 0;
}
