/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - LED blink
 * Toggles an LED on P1.0 every 500 ms using a software delay loop.
 * An LED wired from VCC through 330R to the pin turns ON when the pin is 0.
 * Hardware: LED + 330R between VCC and P1.0 (active low)
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_led_blink.c && packihx emb_led_blink.ihx > emb_led_blink.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define LED P1_0

/* Approximate software delay. One machine cycle = 12 clocks = 1.085 us at
 * 11.0592 MHz; the inner loop count is tuned so one pass takes ~1 ms.
 * (Use a timer when exact timing matters: see emb_timer0_delay.c.) */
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
    while (1) {            /* embedded programs never return from main */
        LED = 0;           /* LED on (sinks current) */
        delay_ms(500);
        LED = 1;           /* LED off */
        delay_ms(500);
    }
}
