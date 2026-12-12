/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - 16x2 LCD in 4-bit mode and custom characters
 * Saves port pins by sending each byte as two nibbles on D4-D7. Also
 * defines a custom character (a heart) in CGRAM and scrolls a message.
 * Hardware: LCD D4-D7 = P2.4-P2.7, RS = P2.0, EN = P2.1, RW = GND
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_lcd_4bit.c && packihx emb_lcd_4bit.ihx > emb_lcd_4bit.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define RS P2_0
#define EN P2_1

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

static void lcd_nibble(unsigned char nibble)
{
    P2 = (P2 & 0x0F) | (nibble & 0xF0);   /* put the high 4 bits on D4-D7 */
    EN = 1;
    delay_ms(1);
    EN = 0;
    delay_ms(1);
}

static void lcd_write(unsigned char value, unsigned char is_data)
{
    RS = is_data;
    lcd_nibble(value);          /* high nibble first */
    lcd_nibble(value << 4);     /* then low nibble */
    if (!is_data && value < 4)
        delay_ms(2);
}

#define lcd_command(c) lcd_write((c), 0)
#define lcd_data(d)    lcd_write((d), 1)

void lcd_init(void)
{
    delay_ms(20);
    RS = 0;
    lcd_nibble(0x30);           /* reset sequence: 8-bit mode three times */
    delay_ms(5);
    lcd_nibble(0x30);
    lcd_nibble(0x30);
    lcd_nibble(0x20);           /* switch to 4-bit mode */
    lcd_command(0x28);          /* 4-bit, 2 lines, 5x8 */
    lcd_command(0x0C);
    lcd_command(0x06);
    lcd_command(0x01);
}

void lcd_print(const char *s)
{
    while (*s)
        lcd_data(*s++);
}

__code unsigned char heart[8] = {0x00, 0x0A, 0x1F, 0x1F, 0x0E, 0x04, 0x00, 0x00};

void main(void)
{
    unsigned char i;
    lcd_init();

    lcd_command(0x40);          /* CGRAM address 0 = custom character code 0 */
    for (i = 0; i < 8; i++)
        lcd_data(heart[i]);

    lcd_command(0x80);
    lcd_print("I ");
    lcd_data(0);                /* print custom character 0 */
    lcd_print(" Embedded C");
    lcd_command(0xC0);
    lcd_print("4-bit LCD mode");

    while (1) {
        delay_ms(400);
        lcd_command(0x18);      /* shift whole display left (scroll) */
    }
}
