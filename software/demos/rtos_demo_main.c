#include "../rtos/mini_rtos.h"
#include "../drivers/uart.h"
static void task_a(void *arg) { (void)arg; uart_puts("A\n"); }
static void task_b(void *arg) { (void)arg; uart_puts("B\n"); }
int main(void) {
  uart_init();
  rtos_init();
  rtos_add_task(task_a, 0);
  rtos_add_task(task_b, 0);
  rtos_start();
  return 0;
}
