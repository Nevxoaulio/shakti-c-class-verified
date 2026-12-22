#include "i2c.h"
#define I2C_BASE 0x00010200u
#define I2C_CR (*(volatile uint32_t *)(I2C_BASE + 0x00))
#define I2C_DR (*(volatile uint32_t *)(I2C_BASE + 0x04))
void i2c_init(void) { I2C_CR = 0; }
int i2c_write(uint8_t addr, const uint8_t *buf, int len) {
  I2C_DR = addr; for (int i = 0; i < len; i++) I2C_DR = buf[i]; return 0;
}
