/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - multiplexed 4-digit seven-segment display
 * Shows a counter 0000-9999 on four common-anode digits that share the
 * segment lines (P2). Digits are enabled one at a time through P1.0-P1.3
 * (PNP transistors, active low) fast enough that all appear lit.
 * Hardware: segments on P2 (common anode), digit enables P1.0-P1.3 via PNP transistors (0 = on)
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_seven_segment_multiplex.c && packihx emb_seven_segment_multiplex.ihx > emb_seven_segment_multiplex.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

__code unsigned char digit_pattern[10] = {
    0xC0, 0xF9, 0xA4, 0xB0, 0x99, 0x92, 0x82, 0xF8, 0x80, 0x90
};

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

/* one refresh pass: each digit is on for ~2 ms -> 8 ms per frame (125 Hz) */
void display(unsigned int value)
{
    unsigned char digits[4], i;
    for (i = 0; i < 4; i++) {         /* split into decimal digits, units first */
        digits[i] = value % 10;
        value /= 10;
    }
    for (i = 0; i < 4; i++) {
        P1 |= 0x0F;                   /* all digits off (avoid ghosting) */
        P2 = digit_pattern[digits[i]];
        P1 &= ~(1 << i);              /* enable digit i (i = 0 is the rightmost) */
        delay_ms(2);
    }
    P1 |= 0x0F;
}

void main(void)
{
    unsigned int count = 0;
    unsigned char frames;
    while (1) {
        for (frames = 0; frames < 12; frames++)   /* ~100 ms per count */
            display(count);
        if (++count > 9999)
            count = 0;
    }
}
