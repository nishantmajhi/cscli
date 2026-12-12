/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - seven-segment display
 * Counts 0-9 on a common-anode 7-segment display connected to P2
 * (segment a = P2.0 ... g = P2.6, dp = P2.7). A lookup table converts each
 * digit into its segment pattern.
 * Hardware: common-anode 7-segment display, segments a-g,dp on P2.0-P2.7 via 220R, anode to VCC
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_seven_segment.c && packihx emb_seven_segment.ihx > emb_seven_segment.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

/* common anode: a segment lights when its pin is 0.
 * bit:  7  6 5 4 3 2 1 0
 *       dp g f e d c b a                                   */
__code unsigned char digit_pattern[10] = {
    0xC0, /* 0 */ 0xF9, /* 1 */ 0xA4, /* 2 */ 0xB0, /* 3 */ 0x99, /* 4 */
    0x92, /* 5 */ 0x82, /* 6 */ 0xF8, /* 7 */ 0x80, /* 8 */ 0x90  /* 9 */
};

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
    unsigned char d;
    while (1) {
        for (d = 0; d < 10; d++) {
            P2 = digit_pattern[d];   /* __code: table is stored in ROM, not scarce RAM */
            delay_ms(1000);
        }
    }
}
