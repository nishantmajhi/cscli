/* Course: CSC165 Discrete Structures
 * Unit 1.3: Sequences and Summations - Arithmetic and Geometric
 * Progressions, Single and Double Summation
 * Generates AP and GP terms, compares loop sums with closed formulas,
 * and evaluates a double summation.
 * Build: gcc -Wall -Wextra -std=c11 ds_sequences_summations.c -o ds_sequences_summations -lm
 * Run:   ./ds_sequences_summations        (no input)
 */
#include <stdio.h>
#include <math.h>

int main(void) {
    /* Arithmetic progression a, a+d, a+2d, ... */
    double a = 3, d = 4;
    int n = 10;
    double sum = 0;
    printf("AP (a=%.0f, d=%.0f): ", a, d);
    for (int k = 0; k < n; k++) {
        double term = a + k * d;
        printf("%.0f ", term);
        sum += term;
    }
    printf("\n  sum by loop = %.0f, formula n/2(2a+(n-1)d) = %.0f\n", sum,
           n / 2.0 * (2 * a + (n - 1) * d));

    /* Geometric progression a, ar, ar^2, ... */
    double g = 2, r = 3;
    sum = 0;
    printf("GP (a=%.0f, r=%.0f): ", g, r);
    for (int k = 0; k < n; k++) {
        double term = g * pow(r, k);
        printf("%.0f ", term);
        sum += term;
    }
    printf("\n  sum by loop = %.0f, formula a(r^n-1)/(r-1) = %.0f\n", sum,
           g * (pow(r, n) - 1) / (r - 1));

    /* Some standard summations */
    long s1 = 0, s2 = 0, s3 = 0;
    for (long k = 1; k <= 100; k++) { s1 += k; s2 += k * k; s3 += k * k * k; }
    printf("\nsum k   (k=1..100) = %ld, formula n(n+1)/2       = %d\n", s1, 100 * 101 / 2);
    printf("sum k^2 (k=1..100) = %ld, formula n(n+1)(2n+1)/6 = %d\n", s2, 100 * 101 * 201 / 6);
    printf("sum k^3 (k=1..100) = %ld, formula (n(n+1)/2)^2   = %d\n", s3, (100 * 101 / 2) * (100 * 101 / 2));

    /* Double summation: sum_{i=1}^{4} sum_{j=1}^{3} (i*j) */
    int dsum = 0;
    for (int i = 1; i <= 4; i++)
        for (int j = 1; j <= 3; j++)
            dsum += i * j;
    printf("\nsum_{i=1..4} sum_{j=1..3} i*j = %d  (= (1+2+3+4)(1+2+3) = %d)\n", dsum, 10 * 6);

    /* Recursively defined sequence a_n = 2a_{n-1} + 1, a_0 = 0 (= 2^n - 1) */
    printf("a_n = 2a_(n-1) + 1, a_0 = 0: ");
    long an = 0;
    for (int k = 0; k <= 10; k++) { printf("%ld ", an); an = 2 * an + 1; }
    printf("\n");
    return 0;
}
