/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - 4x4 matrix keypad scanning
 * Rows on P1.0-P1.3 are driven low one at a time; columns on P1.4-P1.7
 * (inputs with pull-ups) are read. A low column identifies the key, which
 * is shown on a 7-segment display (0-9, A-F) on P2.
 * Hardware: 4x4 keypad rows P1.0-P1.3, columns P1.4-P1.7; common-anode 7-segment on P2
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_keypad_4x4.c && packihx emb_keypad_4x4.ihx > emb_keypad_4x4.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define NO_KEY 0xFF

__code unsigned char keymap[4][4] = {
    {1, 2, 3, 0x0A},
    {4, 5, 6, 0x0B},
    {7, 8, 9, 0x0C},
    {0x0E, 0, 0x0F, 0x0D}       /* '*' = E, '#' = F */
};

/* common-anode patterns for 0-F */
__code unsigned char seg[16] = {
    0xC0, 0xF9, 0xA4, 0xB0, 0x99, 0x92, 0x82, 0xF8,
    0x80, 0x90, 0x88, 0x83, 0xC6, 0xA1, 0x86, 0x8E
};

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

unsigned char keypad_scan(void)
{
    unsigned char row, col, cols;
    for (row = 0; row < 4; row++) {
        P1 = ~(1 << row);               /* this row low, others high, columns = 1 (inputs) */
        cols = (P1 >> 4) & 0x0F;        /* read the column nibble */
        if (cols != 0x0F) {
            delay_ms(20);               /* debounce */
            cols = (P1 >> 4) & 0x0F;
            for (col = 0; col < 4; col++)
                if (!(cols & (1 << col))) {
                    while (((P1 >> 4) & 0x0F) != 0x0F)   /* wait for release */
                        ;
                    return keymap[row][col];
                }
        }
    }
    return NO_KEY;
}

void main(void)
{
    unsigned char key;
    P2 = 0xBF;                          /* show "-" until the first key */
    while (1) {
        key = keypad_scan();
        if (key != NO_KEY)
            P2 = seg[key];
    }
}
