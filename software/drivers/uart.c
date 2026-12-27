#include "uart.h"
#define UART0_BASE 0x00010000u
#define UART_THR (*(volatile uint32_t *)(UART0_BASE + 0x00))
#define UART_LSR (*(volatile uint32_t *)(UART0_BASE + 0x14))
void uart_init(void) { }
void uart_putc(char c) { while ((UART_LSR & 0x20u) == 0) { } UART_THR = (uint32_t)c; }
void uart_puts(const char *s) { while (*s) uart_putc(*s++); }
