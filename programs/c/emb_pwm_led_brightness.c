/* Course: CSC487 Embedded Systems Programming
 * Lab/Unit 2: Timers - software PWM (LED brightness / motor speed)
 * Timer 0 interrupts every ~100 us; the ISR counts 0..99 and holds P1.0
 * low (LED on) while the count is below the duty cycle, giving a 100 Hz PWM.
 * Buttons on P3.2/P3.3 raise/lower the duty cycle in 10% steps.
 * Hardware: LED (active low) or motor driver input on P1.0; buttons P3.2 (up), P3.3 (down)
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_pwm_led_brightness.c && packihx emb_pwm_led_brightness.ihx > emb_pwm_led_brightness.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define PWM_OUT P1_0
#define BTN_UP  P3_2
#define BTN_DN  P3_3

volatile unsigned char duty = 50;      /* percent */
volatile unsigned char phase = 0;

/* 100 us / 1.085 us = 92 counts, mode 2 auto-reload */
void timer0_isr(void) __interrupt(1)
{
    if (++phase >= 100)
        phase = 0;
    PWM_OUT = (phase < duty) ? 0 : 1;  /* active low: 0 = LED on */
}

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

void main(void)
{
    TMOD = (TMOD & 0xF0) | 0x02;
    TH0 = (unsigned char)(256 - 92);
    TL0 = (unsigned char)(256 - 92);
    ET0 = 1;
    EA = 1;
    TR0 = 1;

    while (1) {
        if (BTN_UP == 0 && duty < 100) {
            duty += 10;
            delay_ms(200);                 /* debounce + auto-repeat rate */
        }
        if (BTN_DN == 0 && duty > 0) {
            duty -= 10;
            delay_ms(200);
        }
        P2 = ~duty;                        /* show duty value on LEDs */
    }
}
