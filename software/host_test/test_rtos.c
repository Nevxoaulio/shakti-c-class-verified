#include <stdio.h>
#include "../rtos/mini_rtos.h"
static int a = 0, b = 0;
static void ta(void *arg) { (void)arg; a++; }
static void tb(void *arg) { (void)arg; b++; }
int main(void) {
  rtos_init();
  rtos_add_task(ta, 0);
  rtos_add_task(tb, 0);
  for (int i = 0; i < 10; i++) { ta(0); tb(0); }
  printf("a=%d b=%d\n", a, b);
  if (a == 10 && b == 10) { printf("RTOS_TEST=PASS\n"); return 0; }
  printf("RTOS_TEST=FAIL\n"); return 1;
}
