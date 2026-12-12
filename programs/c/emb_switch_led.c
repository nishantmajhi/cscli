/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - switch input with debouncing
 * Reads a push button on P3.2 and toggles an LED on P1.0 on each press.
 * A port pin is used as input by writing 1 to it first (quasi-bidirectional
 * port). Debouncing: the switch must read the same after 20 ms.
 * Hardware: push button P3.2 to GND (internal pull-up), LED on P1.0 (active low); DIP switches on P2 mirrored to LEDs on P0 via pull-ups
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_switch_led.c && packihx emb_switch_led.ihx > emb_switch_led.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define SWITCH P3_2
#define LED    P1_0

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
    SWITCH = 1;          /* configure as input */
    P2 = 0xFF;           /* whole port as input (DIP switches) */
    LED = 1;             /* LED off */

    while (1) {
        P0 = P2;         /* level mode: copy 8 switches to 8 LEDs */

        if (SWITCH == 0) {               /* pressed (active low) */
            delay_ms(20);                /* wait for contact bounce to settle */
            if (SWITCH == 0) {
                LED = !LED;              /* toggle once per press */
                while (SWITCH == 0)      /* wait for release */
                    ;
                delay_ms(20);
            }
        }
    }
}
