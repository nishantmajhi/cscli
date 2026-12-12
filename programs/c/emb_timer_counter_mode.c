/* Course: CSC487 Embedded Systems Programming
 * Lab/Unit 2: Timers/Counters - Timer 1 as an event counter
 * With C/T = 1 Timer 1 counts falling edges on the T1 pin (P3.5) instead of
 * machine cycles, e.g. pulses from a sensor or push button. The count is
 * shown in binary on LEDs (P2); Timer 0 gates a 1-second window to measure
 * frequency, which is shown on P1.
 * Hardware: pulse source on T1 (P3.5); LEDs on P2 (count) and P1 (pulses per second), active low
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_timer_counter_mode.c && packihx emb_timer_counter_mode.ihx > emb_timer_counter_mode.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

void delay_50ms(void)                   /* Timer 0, mode 1: 46080 counts = 50 ms */
{
    TH0 = (65536 - 46080) >> 8;
    TL0 = (65536 - 46080) & 0xFF;
    TF0 = 0;
    TR0 = 1;
    while (!TF0)
        ;
    TR0 = 0;
}

void main(void)
{
    unsigned char i;
    unsigned int pulses;

    /* Timer1: counter (C/T=1), mode 1 -> 0101; Timer0: timer, mode 1 -> 0001 */
    TMOD = 0x51;
    P3_5 = 1;                           /* T1 pin as input */

    while (1) {
        TH1 = 0;
        TL1 = 0;
        TR1 = 1;                        /* start counting external pulses */
        for (i = 0; i < 20; i++) {      /* 20 x 50 ms = 1 s gate time */
            delay_50ms();
            P2 = ~TL1;                  /* live count, low byte */
        }
        TR1 = 0;
        pulses = ((unsigned int)TH1 << 8) | TL1;
        P1 = ~(unsigned char)(pulses > 255 ? 255 : pulses);   /* frequency in Hz */
    }
}
