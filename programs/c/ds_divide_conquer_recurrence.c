/* Course: CSC165 Discrete Structures
 * Unit 5.3: Introduction to Divide and Conquer Recurrence Relations
 * Evaluates f(n) = a f(n/b) + c n^d numerically for binary search,
 * merge sort and others, and compares the growth with the Master
 * Theorem prediction.
 * Build: gcc -Wall -Wextra -std=c11 ds_divide_conquer_recurrence.c -o ds_divide_conquer_recurrence -lm
 * Run:   ./ds_divide_conquer_recurrence        (no input)
 */
#include <stdio.h>
#include <math.h>

double f(long n, int a, int b, double c, double d) {
    if (n <= 1) return 1;
    return a * f(n / b, a, b, c, d) + c * pow((double)n, d);
}

void study(const char *name, int a, int b, double c, double d) {
    double logba = log(a) / log(b);
    const char *bigO;
    char buf[64];
    if (a < pow(b, d)) { snprintf(buf, sizeof buf, "O(n^%g)", d); bigO = buf; }
    else if (fabs(a - pow(b, d)) < 1e-9) {
        snprintf(buf, sizeof buf, d == 0 ? "O(log n)" : "O(n^%g log n)", d); bigO = buf;
    } else { snprintf(buf, sizeof buf, "O(n^%.3f)", logba); bigO = buf; }

    printf("%s: f(n) = %d f(n/%d) + %g n^%g   Master Theorem: %s\n", name, a, b, c, d, bigO);
    printf("  %10s %16s %10s\n", "n", "f(n)", "growth per doubling of n");
    double prev = 0;
    for (long n = 1024; n <= 1048576; n *= 4) {
        double v = f(n, a, b, c, d);
        printf("  %10ld %16.0f", n, v);
        if (prev > 0) printf(" %10.2f", sqrt(v / prev));   /* per doubling, from n -> 4n */
        printf("\n");
        prev = v;
    }
    printf("\n");
}

int main(void) {
    study("Binary search", 1, 2, 2, 0);       /* f(n) = f(n/2) + 2 */
    study("Merge sort", 2, 2, 1, 1);          /* f(n) = 2f(n/2) + n */
    study("Find max (split)", 2, 2, 2, 0);    /* f(n) = 2f(n/2) + 2 */
    study("Karatsuba multiply", 3, 2, 1, 1);  /* f(n) = 3f(n/2) + n */
    study("Naive matrix D&C", 8, 2, 1, 2);    /* f(n) = 8f(n/2) + n^2 */
    return 0;
}
