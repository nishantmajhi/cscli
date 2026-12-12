/* Course: CSC485 Real Time Systems
 * Unit 7: Performance optimization - Binary Angular Measure (BAM)
 * An angle is stored in a 16-bit unsigned integer where the full circle
 * 360 degrees = 65536. Wrap-around at 360 is free (integer overflow),
 * the top bits index a sine lookup table, and no floating point is needed.
 * Build: gcc -Wall -Wextra -std=c11 rts_binary_angular_measure.c -o rts_binary_angular_measure -lm
 * Run:   ./rts_binary_angular_measure
 */
#define _DEFAULT_SOURCE /* for M_PI */
#include <math.h>
#include <stdint.h>
#include <stdio.h>

#define TABLE_BITS 8
#define TABLE_SIZE (1 << TABLE_BITS)       /* 256 entries for a full circle */

static int16_t sine_table[TABLE_SIZE];     /* sin scaled by 32767 */

static uint16_t deg_to_bam(double deg) { return (uint16_t)(long)lround(deg * 65536.0 / 360.0); }
static double bam_to_deg(uint16_t b) { return b * 360.0 / 65536.0; }

/* table lookup using the top 8 bits, linear interpolation with the low 8 */
static int16_t bam_sin(uint16_t angle) {
    int idx = angle >> (16 - TABLE_BITS);
    int frac = angle & 0xFF;
    int a = sine_table[idx], b = sine_table[(idx + 1) & (TABLE_SIZE - 1)];
    return (int16_t)(a + ((b - a) * frac) / 256);
}

int main(void) {
    for (int i = 0; i < TABLE_SIZE; i++)       /* built once at start-up (or stored in ROM) */
        sine_table[i] = (int16_t)lround(32767 * sin(2 * M_PI * i / TABLE_SIZE));

    printf("1 BAM unit = %.6f degrees\n\n", 360.0 / 65536);
    printf("Degrees   BAM (hex)  back to deg   bam_sin    sin()\n");
    double degs[] = {0, 30, 45, 90, 135, 180, 270, 359.99};
    for (int i = 0; i < 8; i++) {
        uint16_t b = deg_to_bam(degs[i]);
        printf("%7.2f   0x%04X     %9.4f   %8.5f  %8.5f\n", degs[i], b, bam_to_deg(b),
               bam_sin(b) / 32767.0, sin(degs[i] * M_PI / 180));
    }

    uint16_t heading = deg_to_bam(350);
    heading += deg_to_bam(20);                 /* 350 + 20 wraps to 10 automatically */
    printf("\n350 deg + 20 deg = %.2f deg (wrap-around by unsigned overflow)\n", bam_to_deg(heading));
    uint16_t diff = deg_to_bam(10) - deg_to_bam(350);
    printf("10 deg - 350 deg = %.2f deg as a signed difference\n", (int16_t)diff * 360.0 / 65536);
    return 0;
}
