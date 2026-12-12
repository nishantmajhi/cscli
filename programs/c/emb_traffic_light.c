/* Course: CSC487 Embedded Systems Programming
 * Lab: GPIO Programming - traffic light controller (state machine)
 * A four-state finite state machine for a two-road junction (N-S and E-W):
 * each state sets six lamps and lasts a fixed time. A pedestrian button on
 * INT0 shortens the current green phase.
 * Hardware: lamps (active low) on P1: P1.0 NS-red, P1.1 NS-yellow, P1.2 NS-green, P1.3 EW-red, P1.4 EW-yellow, P1.5 EW-green; button on P3.2
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_traffic_light.c && packihx emb_traffic_light.ihx > emb_traffic_light.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

/* lamp bit masks (1 = lamp on; inverted when written to the active-low port) */
#define NS_R 0x01
#define NS_Y 0x02
#define NS_G 0x04
#define EW_R 0x08
#define EW_Y 0x10
#define EW_G 0x20

struct state {
    unsigned char lamps;
    unsigned char seconds;
};

__code struct state fsm[4] = {
    {NS_G | EW_R, 10},   /* 0: north-south go */
    {NS_Y | EW_R, 3},    /* 1: north-south caution */
    {NS_R | EW_G, 10},   /* 2: east-west go */
    {NS_R | EW_Y, 3},    /* 3: east-west caution */
};

volatile __bit request = 0;

void pedestrian_isr(void) __interrupt(0)
{
    request = 1;
}

void delay_100ms(void)
{
    unsigned int i;
    unsigned char j;
    for (i = 0; i < 100; i++)
        for (j = 0; j < 120; j++)
            ;
}

void main(void)
{
    unsigned char s = 0, tenths;
    IT0 = 1;
    EX0 = 1;
    EA = 1;

    while (1) {
        P1 = ~fsm[s].lamps;
        for (tenths = 0; tenths < fsm[s].seconds * 10; tenths++) {
            delay_100ms();
            /* a pedestrian request cuts a green phase short after 3 s */
            if (request && (s == 0 || s == 2) && tenths >= 30)
                break;
        }
        request = 0;
        s = (s + 1) & 3;     /* next state */
    }
}
