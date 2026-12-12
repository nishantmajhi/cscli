/* Course: CSC487 Embedded Systems Programming
 * Lab: Interfacing - DC motor direction and speed with an L293D
 * Two L293D inputs set the direction (10 = forward, 01 = reverse, 00 =
 * stop/brake) and PWM on the enable pin sets the speed. Buttons: P3.2
 * forward, P3.3 reverse, P3.4 stop, P3.5 cycles speed 25/50/75/100%.
 * Hardware: L293D IN1 = P2.0, IN2 = P2.1, EN1 = P2.2 (PWM); buttons P3.2-P3.5 to GND
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_dc_motor_l293d.c && packihx emb_dc_motor_l293d.ihx > emb_dc_motor_l293d.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define IN1 P2_0
#define IN2 P2_1
#define EN1 P2_2

volatile unsigned char speed = 50;      /* percent */
volatile unsigned char phase = 0;

void timer0_isr(void) __interrupt(1)    /* 100 us tick -> 100 Hz PWM */
{
    if (++phase >= 100)
        phase = 0;
    EN1 = phase < speed;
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
    TMOD = (TMOD & 0xF0) | 0x02;
    TH0 = TL0 = (unsigned char)(256 - 92);
    ET0 = 1;
    EA = 1;
    TR0 = 1;
    IN1 = 0;
    IN2 = 0;

    while (1) {
        if (P3_2 == 0) { IN1 = 1; IN2 = 0; }          /* forward */
        if (P3_3 == 0) { IN1 = 0; IN2 = 1; }          /* reverse */
        if (P3_4 == 0) { IN1 = 0; IN2 = 0; }          /* stop */
        if (P3_5 == 0) {                              /* next speed */
            speed = speed >= 100 ? 25 : speed + 25;
            delay_ms(250);
        }
    }
}
