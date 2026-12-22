#include "can.h"
#define CAN_BASE 0x00010600u
#define CAN_TXID (*(volatile uint32_t *)(CAN_BASE + 0x00))
#define CAN_DR   (*(volatile uint32_t *)(CAN_BASE + 0x04))
void can_init(void) { CAN_TXID = 0; }
int can_send(uint32_t id, const uint8_t *data, int len) {
  CAN_TXID = id; for (int i = 0; i < len; i++) CAN_DR = data[i]; return 0;
}
