/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - LED patterns on a port
 * Eight LEDs on P1 show a sequence of patterns: running light (shift),
 * knight-rider bounce, alternating nibbles, and a binary up-counter.
 * Writing a byte to P1 drives all eight pins at once.
 * Hardware: 8 LEDs + 330R from VCC to P1.0-P1.7 (active low)
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_led_patterns.c && packihx emb_led_patterns.ihx > emb_led_patterns.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

/* LEDs are active low, so invert the pattern: 1 in "on" = LED lit */
void show(unsigned char on)
{
    P1 = ~on;
}

void main(void)
{
    unsigned char i, value;

    while (1) {
        /* 1. running light: one LED moves from bit 0 to bit 7 */
        for (i = 0; i < 8; i++) {
            show(1 << i);
            delay_ms(150);
        }
        /* 2. knight rider: back and forth */
        for (i = 0; i < 7; i++) { show(0x01 << i); delay_ms(80); }
        for (i = 0; i < 7; i++) { show(0x80 >> i); delay_ms(80); }
        /* 3. alternate halves */
        for (i = 0; i < 6; i++) {
            show((i & 1) ? 0xF0 : 0x0F);
            delay_ms(250);
        }
        /* 4. binary counter 0..255 */
        value = 0;
        do {
            show(value);
            delay_ms(30);
        } while (++value != 0);
    }
}
