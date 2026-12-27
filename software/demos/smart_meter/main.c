#include "../../drivers/uart.h"
#include "../common/demo_logic.h"
int main(void) {
  uart_init();
  int32_t s[4] = {100, -100, 100, -100};
  int32_t rms = metrology_rms(s, 4);
  uart_puts("SMART_METER_DEMO\n");
  (void)rms;
  for (;;) { }
  return 0;
}
