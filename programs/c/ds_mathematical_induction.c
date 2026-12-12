/* Course: CSC165 Discrete Structures
 * Unit 4.1: Mathematical Induction, Strong Induction
 * Checks a basis step and the inductive step P(k) -> P(k+1) numerically
 * for several classic induction formulas, and the strong-induction
 * postage example (every amount >= 12 cents from 4c and 5c stamps).
 * Build: gcc -Wall -Wextra -std=c11 ds_mathematical_induction.c -o ds_mathematical_induction
 * Run:   ./ds_mathematical_induction        (no input)
 */
#include <stdio.h>

int main(void) {
    int N = 20;

    /* P(n): 1 + 3 + 5 + ... + (2n-1) = n^2 */
    long lhs = 0;
    int ok = 1;
    for (long n = 1; n <= N; n++) {
        lhs += 2 * n - 1;          /* inductive step: add the (n)th odd number */
        if (lhs != n * n) ok = 0;
    }
    printf("Sum of first n odd numbers = n^2 for n=1..%d: %s\n", N, ok ? "holds" : "fails");

    /* P(n): 2^n < n! for n >= 4 (basis n = 4) */
    long p2 = 16, fact = 24;
    ok = 1;
    for (int n = 4; n <= N; n++) {
        if (!(p2 < fact)) ok = 0;
        if (n == N) break;         /* 21! would overflow a 64-bit long */
        p2 *= 2;                   /* 2^(k+1) = 2 * 2^k  <  (k+1) * k! */
        fact *= n + 1;
    }
    printf("2^n < n! for n=4..%d: %s\n", N, ok ? "holds" : "fails");

    /* P(n): n^3 - n is divisible by 3 */
    ok = 1;
    for (long n = 0; n <= 1000; n++) if ((n * n * n - n) % 3 != 0) ok = 0;
    printf("3 | n^3 - n for n=0..1000: %s\n", ok ? "holds" : "fails");

    /* Strong induction: postage of n >= 12 cents with 4c and 5c stamps.
     * Basis 12, 13, 14, 15; then n = (n - 4) + one more 4c stamp. */
    printf("\nPostage with 4c and 5c stamps:\n");
    int fours[41], fives[41];
    fours[12] = 3; fives[12] = 0;
    fours[13] = 2; fives[13] = 1;
    fours[14] = 1; fives[14] = 2;
    fours[15] = 0; fives[15] = 3;
    for (int n = 16; n <= 40; n++) {           /* uses P(n-4), a strong hypothesis */
        fours[n] = fours[n - 4] + 1;
        fives[n] = fives[n - 4];
    }
    for (int n = 12; n <= 40; n++) {
        printf("  %2d = 4*%d + 5*%d%s", n, fours[n], fives[n], (n - 11) % 4 == 0 ? "\n" : "");
        if (4 * fours[n] + 5 * fives[n] != n) printf(" ERROR");
    }
    printf("\n");
    return 0;
}
