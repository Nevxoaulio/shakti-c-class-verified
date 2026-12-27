#include "spi.h"
#define SPI_BASE 0x00010100u
#define SPI_CR (*(volatile uint32_t *)(SPI_BASE + 0x00))
#define SPI_DR (*(volatile uint32_t *)(SPI_BASE + 0x04))
void spi_init(void) { SPI_CR = 0; }
uint8_t spi_xfer(uint8_t b) { SPI_DR = b; return (uint8_t)SPI_DR; }
