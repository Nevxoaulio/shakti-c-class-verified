#include "timer.h"
#define TMR_BASE 0x00010400u
#define TMR_CNT  (*(volatile uint32_t *)(TMR_BASE + 0x00))
#define TMR_CTRL (*(volatile uint32_t *)(TMR_BASE + 0x04))
void timer_init(void) { TMR_CTRL = 1; }
uint32_t timer_ticks(void) { return TMR_CNT; }
