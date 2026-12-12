/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - keypad entry on an LCD (simple password lock)
 * Combines the keypad scanner and the 8-bit LCD driver: the user types a
 * 4-digit code (shown as *), '#' checks it against the stored code and
 * drives a lock relay/LED on P3.0, '*' clears the entry.
 * Hardware: LCD data P2, RS P3.5, EN P3.7; keypad rows P1.0-3, cols P1.4-7; lock LED/relay on P3.0 (active low)
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_keypad_lcd.c && packihx emb_keypad_lcd.ihx > emb_keypad_lcd.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define LCD_DATA P2
#define RS P3_5
#define EN P3_7
#define LOCK P3_0
#define NO_KEY 0

__code char keymap[4][4] = {
    {'1', '2', '3', 'A'},
    {'4', '5', '6', 'B'},
    {'7', '8', '9', 'C'},
    {'*', '0', '#', 'D'}
};
__code char secret[5] = "2079";

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

void lcd_write(unsigned char v, __bit is_data)
{
    RS = is_data;
    LCD_DATA = v;
    EN = 1;
    delay_ms(1);
    EN = 0;
    delay_ms(2);
}

void lcd_print(const char *s)
{
    while (*s)
        lcd_write(*s++, 1);
}

void lcd_init(void)
{
    delay_ms(20);
    lcd_write(0x38, 0);
    lcd_write(0x0C, 0);
    lcd_write(0x06, 0);
    lcd_write(0x01, 0);
}

char keypad_get(void)
{
    unsigned char row, col, cols;
    for (row = 0; row < 4; row++) {
        P1 = ~(1 << row);
        cols = (P1 >> 4) & 0x0F;
        if (cols != 0x0F) {
            delay_ms(20);
            for (col = 0; col < 4; col++)
                if (!(cols & (1 << col))) {
                    while (((P1 >> 4) & 0x0F) != 0x0F)
                        ;
                    return keymap[row][col];
                }
        }
    }
    return NO_KEY;
}

void prompt(void)
{
    lcd_write(0x01, 0);
    lcd_print("Enter code:");
    lcd_write(0xC0, 0);
}

void main(void)
{
    char entry[5];
    unsigned char n = 0, i, ok;
    char k;

    LOCK = 1;
    lcd_init();
    prompt();
    while (1) {
        k = keypad_get();
        if (k == NO_KEY)
            continue;
        if (k == '*') {                         /* clear */
            n = 0;
            prompt();
        } else if (k == '#') {                  /* check */
            ok = (n == 4);
            for (i = 0; i < 4 && ok; i++)
                if (entry[i] != secret[i]) ok = 0;
            lcd_write(0x01, 0);
            if (ok) {
                lcd_print("Access granted");
                LOCK = 0;                       /* open for 3 s */
                delay_ms(3000);
                LOCK = 1;
            } else {
                lcd_print("Wrong code");
                delay_ms(1500);
            }
            n = 0;
            prompt();
        } else if (k >= '0' && k <= '9' && n < 4) {
            entry[n++] = k;
            lcd_write('*', 1);                  /* never echo the digit itself */
        }
    }
}
