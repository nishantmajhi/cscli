/* Course: CSC487 Embedded Systems Programming
 * Lab/Unit 2: Timers - accurate delay with Timer 0 in mode 1 (polling)
 * Timer 0 counts machine cycles (1.085 us each at 11.0592 MHz). Loading
 * TH0:TL0 = 65536 - 922 = 0xFC66 makes it overflow after ~1 ms; the program
 * polls TF0. A 1 Hz square wave appears on P1.0 and an LED on P1.1 blinks.
 * Hardware: LED on P1.1 (active low); oscilloscope on P1.0
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_timer0_delay.c && packihx emb_timer0_delay.ihx > emb_timer0_delay.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

/* 1 ms = 1000 us / 1.085 us = 921.6 counts -> reload 65536 - 922 = 64614 = 0xFC66 */
#define RELOAD_H 0xFC
#define RELOAD_L 0x66

void timer0_delay_1ms(void)
{
    TH0 = RELOAD_H;
    TL0 = RELOAD_L;
    TF0 = 0;
    TR0 = 1;              /* start timer */
    while (!TF0)          /* wait for overflow flag */
        ;
    TR0 = 0;              /* stop timer */
    TF0 = 0;              /* clear the flag for next time */
}

void delay_ms(unsigned int ms)
{
    while (ms--)
        timer0_delay_1ms();
}

void main(void)
{
    /* TMOD: GATE C/T M1 M0 for Timer1 (high nibble) and Timer0 (low nibble).
     * 0x01 = Timer0, timer (not counter), mode 1 (16-bit) */
    TMOD = (TMOD & 0xF0) | 0x01;
    while (1) {
        P1_0 = !P1_0;     /* 500 ms high + 500 ms low = 1 Hz */
        P1_1 = P1_0;
        delay_ms(500);
    }
}
