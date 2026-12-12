/* Course: CSC487 Embedded Systems Programming
 * Lab/Unit 2: Interrupts - Timer 0 interrupt (periodic tick)
 * Timer 0 in mode 2 (8-bit auto-reload) interrupts every 250 us without
 * reloading in software. The ISR keeps a software clock: it produces a 2 kHz
 * square wave on P1.7, blinks P1.0 every 500 ms and counts seconds on P2.
 * Hardware: LED P1.0, LEDs P2 (seconds, active low), buzzer/scope on P1.7
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_timer_interrupt.c && packihx emb_timer_interrupt.ihx > emb_timer_interrupt.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

volatile unsigned int ticks = 0;
volatile unsigned char seconds = 0;

/* 250 us / 1.085 us = 230 counts -> TH0 = 256 - 230 = 26 */
void timer0_isr(void) __interrupt(1)   /* vector 0x000B; TF0 is cleared by hardware */
{
    P1_7 = !P1_7;                      /* 250 us half period -> 2 kHz */
    if (++ticks == 2000) {             /* 2000 x 250 us = 0.5 s */
        ticks = 0;
        P1_0 = !P1_0;
        if (P1_0)
            P2 = ~(++seconds);
    }
}

void main(void)
{
    TMOD = (TMOD & 0xF0) | 0x02;       /* Timer0 mode 2: auto-reload from TH0 */
    TH0 = 256 - 230;
    TL0 = 256 - 230;
    ET0 = 1;                           /* enable Timer0 interrupt */
    EA = 1;
    TR0 = 1;
    while (1) {
        /* main loop is free for other work; could also enter idle mode: */
        PCON |= 0x01;                  /* IDL: sleep until the next interrupt */
    }
}
