/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - 16x2 character LCD (HD44780) in 8-bit mode
 * A small LCD driver: send commands/data with an Enable pulse, initialise
 * the controller (8-bit, 2 lines, 5x8 font), position the cursor and print
 * strings and a running counter.
 * Hardware: LCD D0-D7 = P2, RS = P3.5, RW = GND, EN = P3.7, contrast pot on VEE
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_lcd_16x2.c && packihx emb_lcd_16x2.ihx > emb_lcd_16x2.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define LCD_DATA P2
#define RS P3_5
#define EN P3_7

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

/* the LCD latches D0-D7 on the falling edge of EN */
static void lcd_pulse(void)
{
    EN = 1;
    delay_ms(1);
    EN = 0;
    delay_ms(1);
}

void lcd_command(unsigned char cmd)
{
    RS = 0;                 /* RS = 0: instruction register */
    LCD_DATA = cmd;
    lcd_pulse();
    if (cmd < 4)            /* clear and home are slow (1.6 ms) */
        delay_ms(2);
}

void lcd_data(unsigned char ch)
{
    RS = 1;                 /* RS = 1: data register (character code) */
    LCD_DATA = ch;
    lcd_pulse();
}

void lcd_init(void)
{
    EN = 0;
    delay_ms(20);           /* power-on wait > 15 ms */
    lcd_command(0x38);      /* function set: 8-bit, 2 lines, 5x8 dots */
    lcd_command(0x38);
    lcd_command(0x0C);      /* display on, cursor off, blink off */
    lcd_command(0x06);      /* entry mode: increment, no shift */
    lcd_command(0x01);      /* clear display */
}

void lcd_goto(unsigned char row, unsigned char col)
{
    /* DDRAM address: line 1 starts at 0x00, line 2 at 0x40; command = 0x80 | address */
    lcd_command((row == 0 ? 0x80 : 0xC0) + col);
}

void lcd_print(const char *s)
{
    while (*s)
        lcd_data(*s++);
}

void lcd_print_uint(unsigned int n)
{
    char buf[6];
    unsigned char i = 5;
    buf[5] = '\0';
    do {
        buf[--i] = '0' + n % 10;
        n /= 10;
    } while (n && i);
    lcd_print(&buf[i]);
}

void main(void)
{
    unsigned int count = 0;
    lcd_init();
    lcd_goto(0, 0);
    lcd_print("BSc CSIT  8051");
    lcd_goto(1, 0);
    lcd_print("Count: ");
    while (1) {
        lcd_goto(1, 7);
        lcd_print_uint(count++);
        lcd_print("   ");          /* erase leftover digits */
        delay_ms(500);
    }
}
