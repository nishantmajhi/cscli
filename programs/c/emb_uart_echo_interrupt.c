/* Course: CSC487 Embedded Systems Programming
 * Lab/Unit 2: Serial communication - interrupt-driven receive and simple commands
 * The serial ISR (vector 0x0023) stores received bytes in a ring buffer;
 * the main loop echoes them and interprets one-letter commands that switch
 * LEDs on P1: '1'-'8' toggle LED n, 'a' all on, 'o' all off, '?' status.
 * Hardware: RXD P3.0 / TXD P3.1 via MAX232 to a terminal at 9600 8N1; LEDs on P1 (active low)
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_uart_echo_interrupt.c && packihx emb_uart_echo_interrupt.ihx > emb_uart_echo_interrupt.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define BUF_SIZE 16                       /* power of two for cheap wrap-around */

volatile unsigned char rx_buf[BUF_SIZE];
volatile unsigned char rx_head = 0;       /* written by the ISR */
unsigned char rx_tail = 0;                /* read by main */

void serial_isr(void) __interrupt(4)
{
    if (RI) {
        RI = 0;
        rx_buf[rx_head] = SBUF;
        rx_head = (rx_head + 1) & (BUF_SIZE - 1);
    }
    /* TI is handled by polling in uart_putc, so it is not cleared here */
}

void uart_putc(char c)
{
    ES = 0;                               /* keep the ISR from seeing TI */
    SBUF = c;
    while (!TI)
        ;
    TI = 0;
    ES = 1;
}

void uart_puts(const char *s)
{
    while (*s)
        uart_putc(*s++);
}

void main(void)
{
    unsigned char c, i;

    TMOD = (TMOD & 0x0F) | 0x20;          /* Timer1 mode 2, 9600 baud */
    TH1 = 0xFD;
    SCON = 0x50;
    TR1 = 1;
    ES = 1;                               /* serial interrupt */
    EA = 1;
    P1 = 0xFF;
    uart_puts("\r\nLED controller: 1-8 toggle, a = all on, o = all off, ? = status\r\n");

    while (1) {
        if (rx_tail == rx_head)
            continue;                     /* nothing received yet */
        c = rx_buf[rx_tail];
        rx_tail = (rx_tail + 1) & (BUF_SIZE - 1);

        uart_putc(c);                     /* echo */
        if (c >= '1' && c <= '8')
            P1 ^= 1 << (c - '1');
        else if (c == 'a')
            P1 = 0x00;
        else if (c == 'o')
            P1 = 0xFF;
        else if (c == '?') {
            uart_puts(" LEDs on: ");
            for (i = 0; i < 8; i++)
                uart_putc((P1 & (1 << i)) ? '-' : '1' + i);
        }
        uart_puts("\r\n");
    }
}
