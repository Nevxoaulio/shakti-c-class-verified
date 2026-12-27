#ifndef MINI_RTOS_H
#define MINI_RTOS_H

typedef void (*rtos_task_fn)(void *);

void rtos_init(void);
int  rtos_add_task(rtos_task_fn fn, void *arg);
void rtos_start(void);

#endif
