/* Course: CSC487 Embedded Systems Programming
 * Unit 5: Efficient C Programming for ARM - data types, loops and function calls
 * Guidelines from the ARM System Developer's Guide, demonstrated and timed:
 *  - use 32-bit int/unsigned for locals and loop counters (char/short force
 *    extra masking instructions on a 32-bit ARM),
 *  - count loops down to zero (compare-with-zero is free after SUBS),
 *  - unroll small loops to cut loop overhead,
 *  - keep functions to <= 4 arguments (passed in r0-r3, more go on the stack).
 * Build: gcc -Wall -Wextra -std=c11 -O2 emb_efficient_c_types_loops.c -o emb_efficient_c_types_loops
 *        (view the code with: gcc -O2 -S, or arm-none-eabi-gcc -O2 -S if installed)
 * Run:   ./emb_efficient_c_types_loops
 */
#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <time.h>

#define N 4096
static int data[N];

/* checksum with a char loop counter: wraps at 255, and needs masking on ARM */
int checksum_char_index(const int *d) {
    int sum = 0;
    for (unsigned short i = 0; i < 64; i++)  /* short: the compiler must keep it 16-bit */
        sum += d[i];
    return sum;
}

int checksum_up(const int *d, unsigned n) {
    int sum = 0;
    for (unsigned i = 0; i < n; i++)
        sum += d[i];
    return sum;
}

/* count down: the loop test becomes "SUBS r1, r1, #1 ; BNE loop" on ARM */
int checksum_down(const int *d, unsigned n) {
    int sum = 0;
    for (unsigned i = n; i != 0; i--)
        sum += *d++;
    return sum;
}

/* unrolled by 4 (n must be a multiple of 4) */
int checksum_unrolled(const int *d, unsigned n) {
    int sum = 0;
    for (unsigned i = n / 4; i != 0; i--) {
        sum += d[0];
        sum += d[1];
        sum += d[2];
        sum += d[3];
        d += 4;
    }
    return sum;
}

/* more than four arguments: on ARM the fifth and sixth are passed on the stack */
int six_args(int a, int b, int c, int d, int e, int f) { return a + b + c + d + e + f; }

/* better: pass a pointer to a struct (one register) */
struct params { int a, b, c, d, e, f; };
int struct_arg(const struct params *p) { return p->a + p->b + p->c + p->d + p->e + p->f; }

static double time_it(int (*fn)(const int *, unsigned), int *result) {
    struct timespec s, e;
    volatile int r = 0;               /* volatile: keep the calls from being optimized away */
    clock_gettime(CLOCK_MONOTONIC, &s);
    for (int k = 0; k < 20000; k++) r = fn(data, N);
    clock_gettime(CLOCK_MONOTONIC, &e);
    *result = r;
    return (e.tv_sec - s.tv_sec) * 1e3 + (e.tv_nsec - s.tv_nsec) / 1e6;
}

int main(void) {
    for (int i = 0; i < N; i++) data[i] = i % 7;
    int r1, r2, r3;
    double t1 = time_it(checksum_up, &r1);
    double t2 = time_it(checksum_down, &r2);
    double t3 = time_it(checksum_unrolled, &r3);
    printf("Loop style            time (ms)   result\n");
    printf("count up              %8.2f   %d\n", t1, r1);
    printf("count down            %8.2f   %d\n", t2, r2);
    printf("unrolled x4           %8.2f   %d\n", t3, r3);
    printf("(on a desktop CPU with -O2 the compiler already optimizes heavily;\n"
           " the instruction-count savings matter most on small ARM cores)\n\n");

    printf("sizeof: char %zu, short %zu, int %zu, long %zu, pointer %zu\n",
           sizeof(char), sizeof(short), sizeof(int), sizeof(long), sizeof(void *));
    printf("checksum of the first 64 values with a short counter: %d\n", checksum_char_index(data));
    struct params p = {1, 2, 3, 4, 5, 6};
    printf("six_args = %d, struct_arg = %d\n", six_args(1, 2, 3, 4, 5, 6), struct_arg(&p));

    uint8_t small = 250;
    small += 10;                                  /* char arithmetic wraps */
    printf("uint8_t 250 + 10 = %u (wrap-around, needs an AND #0xFF on ARM)\n", small);
    return 0;
}
