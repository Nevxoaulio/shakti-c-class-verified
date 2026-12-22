#include "pwm.h"
#define PWM_BASE 0x00010500u
#define PWM_DUTY(ch) (*(volatile uint32_t *)(PWM_BASE + 0x04 * (ch)))
void pwm_init(void) { for (int i = 0; i < 8; i++) PWM_DUTY(i) = 0; }
void pwm_set(uint32_t ch, uint32_t duty) { if (ch < 8) PWM_DUTY(ch) = duty; }
