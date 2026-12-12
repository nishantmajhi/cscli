/* Course: CSC485 Real Time Systems
 * Unit 4: Scheduling flexible computations - imprecise computation model
 * Each job has a mandatory part that must finish and an optional part that
 * improves the result. Here the job computes pi with a series: the
 * mandatory part gives a coarse value, optional iterations refine it until
 * the time budget (deadline) is used up; the error shrinks with more time.
 * Build: gcc -Wall -Wextra -std=c11 rts_imprecise_computation.c -o rts_imprecise_computation -lm
 * Run:   ./rts_imprecise_computation
 */
#define _DEFAULT_SOURCE /* POSIX clocks and M_PI */
#include <math.h>
#include <stdio.h>
#include <time.h>

static double elapsed_us(const struct timespec *s) {
    struct timespec n;
    clock_gettime(CLOCK_MONOTONIC, &n);
    return (n.tv_sec - s->tv_sec) * 1e6 + (n.tv_nsec - s->tv_nsec) / 1e3;
}

/* Leibniz series pi = 4(1 - 1/3 + 1/5 - ...); returns the estimate */
static double job(double budget_us, long *terms_out) {
    struct timespec start;
    clock_gettime(CLOCK_MONOTONIC, &start);
    double sum = 0;
    long k = 0;
    for (; k < 1000; k++)                                /* mandatory part */
        sum += (k % 2 ? -4.0 : 4.0) / (2 * k + 1);
    while (elapsed_us(&start) < budget_us)               /* optional part, checked in chunks */
        for (int c = 0; c < 1000; c++, k++)
            sum += (k % 2 ? -4.0 : 4.0) / (2 * k + 1);
    *terms_out = k;
    return sum;
}

int main(void) {
    double budgets[] = {0, 50, 200, 1000, 5000};
    printf("Budget(us)  terms      estimate        error\n");
    for (int i = 0; i < 5; i++) {
        long terms;
        double pi = job(budgets[i], &terms);
        printf("%9.0f  %8ld  %.10f  %.2e\n", budgets[i], terms, pi, fabs(pi - M_PI));
    }
    printf("\nWith a tight deadline only the mandatory part runs (large error);\n"
           "spare time is spent on the optional part (smaller error).\n");
    return 0;
}
