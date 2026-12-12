/* Course: CSC487 Embedded Systems Programming
 * Lab: Interfacing - stepper motor (full step and half step)
 * Energises the four coils of a unipolar stepper motor through a ULN2003
 * driver using full-step (4 states) or half-step (8 states, double the
 * resolution) sequences. P3.2 selects direction, P3.3 selects the mode.
 * Hardware: ULN2003 inputs on P2.0-P2.3 -> stepper coils A, B, C, D; switches on P3.2 (dir) and P3.3 (half step)
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_stepper_motor.c && packihx emb_stepper_motor.ihx > emb_stepper_motor.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

#define DIR_SWITCH  P3_2
#define HALF_SWITCH P3_3

__code unsigned char full_step[4] = {0x09, 0x0C, 0x06, 0x03};  /* two coils on: more torque */
__code unsigned char half_step[8] = {0x01, 0x03, 0x02, 0x06, 0x04, 0x0C, 0x08, 0x09};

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
    signed char index = 0;
    unsigned char steps;
    while (1) {
        steps = HALF_SWITCH ? 4 : 8;              /* switch open (1) = full step */
        if (DIR_SWITCH)
            index = (index + 1) % steps;          /* clockwise */
        else
            index = (index + steps - 1) % steps;  /* counter-clockwise */
        P2 = (P2 & 0xF0) | (steps == 4 ? full_step[index] : half_step[index]);
        delay_ms(10);                             /* step rate sets the speed */
    }
}
