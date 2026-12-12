/* Course: CSC487 Embedded Systems Programming
 * Lab: Interfacing - ADC0804 analog-to-digital converter
 * Starts a conversion with a WR pulse, waits for INTR to go low, reads the
 * 8-bit result with RD, shows it on LEDs and sends the voltage over the UART
 * (Vref/2 = 2.5 V -> 0..5 V input, 19.6 mV per step).
 * Hardware: ADC0804 D0-D7 = P1, CS = GND, RD = P3.7, WR = P3.6, INTR = P3.2; pot on VIN+; LEDs on P2; UART 9600
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_adc0804.c && packihx emb_adc0804.ihx > emb_adc0804.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define ADC_DATA P1
#define ADC_RD   P3_7
#define ADC_WR   P3_6
#define ADC_INTR P3_2

void uart_init(void)
{
    TMOD = (TMOD & 0x0F) | 0x20;
    TH1 = 0xFD;
    SCON = 0x50;
    TR1 = 1;
}

void uart_putc(char c)
{
    SBUF = c;
    while (!TI)
        ;
    TI = 0;
}

void delay_ms(unsigned int ms)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < ms; i++)
        for (j = 0; j < 120; j++)
            ;
}

unsigned char adc_read(void)
{
    unsigned char value;
    ADC_WR = 0;              /* low-to-high edge on WR starts the conversion */
    ADC_WR = 1;
    while (ADC_INTR == 1)    /* INTR goes low when the conversion (~100 us) is done */
        ;
    ADC_RD = 0;              /* RD low puts the result on the data bus */
    value = ADC_DATA;
    ADC_RD = 1;
    return value;
}

void main(void)
{
    unsigned char v;
    unsigned int millivolts;

    ADC_DATA = 0xFF;         /* port as input */
    ADC_INTR = 1;
    ADC_RD = 1;
    ADC_WR = 1;
    uart_init();

    while (1) {
        v = adc_read();
        P2 = ~v;                                   /* binary on LEDs */
        millivolts = (unsigned int)((unsigned long)v * 5000 / 255);
        /* print "V=x.xxx" */
        uart_putc('V');
        uart_putc('=');
        uart_putc('0' + millivolts / 1000);
        uart_putc('.');
        uart_putc('0' + (millivolts / 100) % 10);
        uart_putc('0' + (millivolts / 10) % 10);
        uart_putc('0' + millivolts % 10);
        uart_putc('\r');
        uart_putc('\n');
        delay_ms(500);
    }
}
