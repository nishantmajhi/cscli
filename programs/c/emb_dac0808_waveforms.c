/* Course: CSC487 Embedded Systems Programming
 * Lab: Interfacing - DAC0808 waveform generator
 * Writes samples to an 8-bit DAC on P1 to generate square, triangle,
 * sawtooth and sine waves (sine from a 32-entry lookup table). Switches on
 * P3.0-P3.1 select the waveform.
 * Hardware: DAC0808 D0-D7 = P1 (current output -> op-amp I/V converter), select switches on P3.0-P3.1
 * Target: 8051 family (AT89C51/AT89S52) at 11.0592 MHz, SDCC (Keil C51 needs <reg51.h>, sbit).
 * Build: sdcc -mmcs51 emb_dac0808_waveforms.c && packihx emb_dac0808_waveforms.ihx > emb_dac0808_waveforms.hex  (load the .hex in Proteus or a programmer)
 */
#include <8051.h>

/* one period of sin, 32 samples, scaled to 0..255: 128 + 127*sin(2*pi*k/32) */
__code unsigned char sine[32] = {
    128, 153, 177, 199, 218, 234, 245, 253, 255, 253, 245, 234, 218, 199, 177, 153,
    128, 103,  79,  57,  38,  22,  11,   3,   1,   3,  11,  22,  38,  57,  79, 103
};

void delay_short(unsigned char n)
{
    while (n--)
        ;
}

void main(void)
{
    unsigned char i, mode;
    P3 |= 0x03;                       /* switch inputs */
    while (1) {
        mode = P3 & 0x03;
        switch (mode) {
        case 0:                       /* square wave */
            P1 = 0xFF; delay_short(200);
            P1 = 0x00; delay_short(200);
            break;
        case 1:                       /* triangle: ramp up, ramp down */
            for (i = 0; i < 255; i++) P1 = i;
            for (i = 255; i > 0; i--) P1 = i;
            break;
        case 2:                       /* sawtooth: ramp up, sudden drop */
            i = 0;
            do { P1 = i; } while (++i != 0);
            break;
        default:                      /* sine from the table */
            for (i = 0; i < 32; i++) {
                P1 = sine[i];
                delay_short(10);
            }
            break;
        }
    }
}
