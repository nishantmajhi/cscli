/* Course: CSC487 Embedded Systems Programming
 * Lab/Unit 2: Interrupts - external interrupt INT0 / INT1
 * A falling edge on INT0 (P3.2) runs an interrupt service routine that
 * increments a counter shown on P2; INT1 (P3.3) resets it. The main loop
 * meanwhile blinks an LED, showing that interrupts preempt normal code.
 * Vector addresses: INT0 = 0x0003 (number 0), INT1 = 0x0013 (number 2).
 * Hardware: push buttons on P3.2 and P3.3 to GND; LEDs on P2 (count) and P1.0, active low
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_external_interrupt.c && packihx emb_external_interrupt.ihx > emb_external_interrupt.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

volatile unsigned char count = 0;   /* shared with the ISR: must be volatile */

void int0_isr(void) __interrupt(0)  /* IE0 */
{
    count++;
    P2 = ~count;
}

void int1_isr(void) __interrupt(2)  /* IE1 */
{
    count = 0;
    P2 = 0xFF;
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
    IT0 = 1;          /* INT0 edge triggered (falling edge), 0 = level triggered */
    IT1 = 1;
    EX0 = 1;          /* enable external interrupt 0 */
    EX1 = 1;
    PX0 = 1;          /* INT0 has high priority */
    EA = 1;           /* global interrupt enable */
    P2 = 0xFF;

    while (1) {       /* background task */
        P1_0 = !P1_0;
        delay_ms(300);
    }
}
