/* Course: CSC485 Real Time Systems
 * Unit 7: Performance optimization - scaled numbers (fixed-point arithmetic)
 * Many embedded CPUs lack a floating-point unit. Values are stored as
 * integers scaled by 2^16 (Q16.16): add/subtract are plain integer ops,
 * multiply needs a 64-bit product shifted back, divide pre-shifts. Compares
 * results and speed with double.
 * Build: gcc -Wall -Wextra -std=c11 rts_scaled_numbers_fixed_point.c -o rts_scaled_numbers_fixed_point
 * Run:   ./rts_scaled_numbers_fixed_point
 */
#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <time.h>

typedef int32_t fix16;                       /* Q16.16 */
#define FRAC_BITS 16
#define ONE (1 << FRAC_BITS)

static fix16 from_double(double d) { return (fix16)(d * ONE + (d >= 0 ? 0.5 : -0.5)); }
static double to_double(fix16 f) { return (double)f / ONE; }
static fix16 fmul(fix16 a, fix16 b) { return (fix16)(((int64_t)a * b) >> FRAC_BITS); }
static fix16 fdiv(fix16 a, fix16 b) { return (fix16)(((int64_t)a << FRAC_BITS) / b); }

static double now_s(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}

int main(void) {
    fix16 a = from_double(3.75), b = from_double(-1.2);
    printf("Resolution = 1/%d = %.8f, range = +/- %d\n\n", ONE, 1.0 / ONE, 1 << 15);
    printf("a = 3.75  stored as 0x%08X\n", (unsigned)a);
    printf("b = -1.2  stored as 0x%08X (not exact: %.8f)\n", (unsigned)b, to_double(b));
    printf("a + b = %.6f   (double: %.6f)\n", to_double(a + b), 3.75 - 1.2);
    printf("a * b = %.6f   (double: %.6f)\n", to_double(fmul(a, b)), 3.75 * -1.2);
    printf("a / b = %.6f   (double: %.6f)\n", to_double(fdiv(a, b)), 3.75 / -1.2);

    /* a typical control-loop filter: y = y + k*(x - y) */
    fix16 y = 0, k = from_double(0.1);
    double yd = 0;
    for (int i = 0; i < 50; i++) {
        fix16 x = from_double(10.0);
        y += fmul(k, x - y);
        yd += 0.1 * (10.0 - yd);
    }
    printf("\nLow-pass filter after 50 steps: fixed %.6f, double %.6f\n", to_double(y), yd);

    volatile fix16 fy = 0;
    volatile double dy = 0;
    double t0 = now_s();
    for (int i = 0; i < 10000000; i++) fy = fmul(fy + 1, k);
    double t1 = now_s();
    for (int i = 0; i < 10000000; i++) dy = (dy + 1) * 0.1;
    double t2 = now_s();
    printf("10M multiply-adds: fixed %.3f s, double %.3f s (on a PC with an FPU they are similar;\n"
           "on an FPU-less microcontroller fixed point is many times faster)\n", t1 - t0, t2 - t1);
    return 0;
}
