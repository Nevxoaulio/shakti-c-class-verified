#include "mini_rtos.h"

#define MAX_TASKS 4

typedef struct {
    rtos_task_fn fn;
    void         *arg;
    int           enabled;
} rtos_task_t;

static rtos_task_t rtos_tasks[MAX_TASKS];
static int         rtos_n = 0;

void rtos_init(void) {
    rtos_n = 0;
    for (int i = 0; i < MAX_TASKS; i++) rtos_tasks[i].enabled = 0;
}

int rtos_add_task(rtos_task_fn fn, void *arg) {
    if (rtos_n >= MAX_TASKS) return -1;
    rtos_tasks[rtos_n].fn      = fn;
    rtos_tasks[rtos_n].arg     = arg;
    rtos_tasks[rtos_n].enabled = 1;
    return rtos_n++;
}

void rtos_start(void) {
    for (;;) {
        for (int i = 0; i < rtos_n; i++) {
            if (rtos_tasks[i].enabled && rtos_tasks[i].fn) {
                rtos_tasks[i].fn(rtos_tasks[i].arg);
            }
        }
    }
}
