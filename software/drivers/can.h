#ifndef CAN_H
#define CAN_H
#include <stdint.h>
void can_init(void);
int can_send(uint32_t id, const uint8_t *data, int len);
#endif
