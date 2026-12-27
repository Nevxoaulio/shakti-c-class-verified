#include "gpio.h"
#define GPIO_BASE 0x00010300u
#define GPIO_OUT (*(volatile uint32_t *)(GPIO_BASE + 0x00))
#define GPIO_IN  (*(volatile uint32_t *)(GPIO_BASE + 0x04))
void gpio_init(void) { GPIO_OUT = 0; }
void gpio_set(uint32_t v) { GPIO_OUT = v; }
uint32_t gpio_get(void) { return GPIO_IN; }
