#include "../../drivers/uart.h"
#include "../common/demo_logic.h"
int main(void) {
  uart_init();
  int32_t soh = bms_soh_pct(3900, 1000, 25);
  uart_puts("EV_BMS_DEMO\n");
  (void)soh;
  for (;;) { }
  return 0;
}
