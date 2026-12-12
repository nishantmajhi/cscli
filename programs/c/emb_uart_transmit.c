/* Course: CSC487 Embedded Systems Programming
 * Lab/Unit 2: Serial communication - UART transmit at 9600 baud
 * Configures the serial port in mode 1 (8-bit UART) with Timer 1 in mode 2
 * as baud-rate generator: TH1 = 256 - 11059200/(32*12*9600) = 0xFD. Sends a
 * greeting and a counter every second (view on Proteus Virtual Terminal or
 * a PC terminal through a MAX232).
 * Hardware: TXD P3.1 -> MAX232 -> PC (or Proteus virtual terminal), 9600 8N1
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_uart_transmit.c && packihx emb_uart_transmit.ihx > emb_uart_transmit.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

void uart_init(void)
{
    TMOD = (TMOD & 0x0F) | 0x20;   /* Timer1 mode 2 (8-bit auto-reload) */
    TH1 = 0xFD;                    /* 9600 baud at 11.0592 MHz */
    SCON = 0x50;                   /* mode 1, REN = 1 (receiver enabled) */
    TR1 = 1;
}

void uart_putc(char c)
{
    SBUF = c;                      /* writing SBUF starts transmission */
    while (!TI)                    /* TI = 1 when the stop bit has been sent */
        ;
    TI = 0;
}

void uart_puts(const char *s)
{
    while (*s) {
        if (*s == '\n')
            uart_putc('\r');       /* terminals expect CR LF */
        uart_putc(*s++);
    }
}

void uart_put_uint(unsigned int n)
{
    char buf[6];
    unsigned char i = 5;
    buf[5] = '\0';
    do {
        buf[--i] = '0' + n % 10;
        n /= 10;
    } while (n && i);
    uart_puts(&buf[i]);
}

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
    unsigned int n = 0;
    uart_init();
    uart_puts("Hello from the 8051 UART!\n");
    while (1) {
        uart_puts("count = ");
        uart_put_uint(n++);
        uart_puts("\n");
        delay_ms(1000);
    }
}
