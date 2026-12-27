#ifndef GPIO_H
#define GPIO_H
#include <stdint.h>
void gpio_init(void);
void gpio_set(uint32_t v);
uint32_t gpio_get(void);
#endif
