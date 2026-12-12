/* Course: CSC211 Data Structures and Algorithms
 * Unit 1.3-1.4: Introduction to Algorithms, Asymptotic Notations and
 * Common Functions
 * Tabulates log n, n, n log n, n^2, n^3, 2^n, and counts the basic
 * operations of O(1), O(log n), O(n), O(n log n) and O(n^2) code.
 * Build: gcc -Wall -Wextra -std=c11 dsa_asymptotic_analysis.c -o dsa_asymptotic_analysis -lm
 * Run:   ./dsa_asymptotic_analysis        (no input)
 */
#include <stdio.h>
#include <math.h>

long opsConstant(long n)  { (void)n; return 1; }
long opsLog(long n)       { long c = 0; for (long i = n; i > 1; i /= 2) c++; return c; }
long opsLinear(long n)    { long c = 0; for (long i = 0; i < n; i++) c++; return c; }
long opsNLogN(long n)     { long c = 0; for (long i = 0; i < n; i++) for (long j = n; j > 1; j /= 2) c++; return c; }
long opsQuadratic(long n) { long c = 0; for (long i = 0; i < n; i++) for (long j = 0; j < i; j++) c++; return c; }

int main(void) {
    printf("Growth of common functions:\n");
    printf("%8s %8s %10s %12s %14s %18s\n", "n", "log2 n", "n log2 n", "n^2", "n^3", "2^n");
    for (int n = 1; n <= 64; n *= 2)
        printf("%8d %8.0f %10.0f %12.0f %14.0f %18.0f\n", n, log2(n), n * log2(n),
               pow(n, 2), pow(n, 3), pow(2, n));

    printf("\nBasic-operation counts of sample code:\n");
    printf("%8s %6s %8s %8s %12s %14s\n", "n", "O(1)", "O(logn)", "O(n)", "O(nlogn)", "O(n^2)=n(n-1)/2");
    for (long n = 10; n <= 10000; n *= 10)
        printf("%8ld %6ld %8ld %8ld %12ld %14ld\n", n, opsConstant(n), opsLog(n), opsLinear(n),
               opsNLogN(n), opsQuadratic(n));

    /* Big-O witness: f(n) = 3n^2 + 5n + 2 <= 4n^2 for all n >= k */
    long k = 1;
    while (3 * k * k + 5 * k + 2 > 4 * k * k) k++;
    printf("\nf(n) = 3n^2 + 5n + 2 is O(n^2): witnesses C = 4, k = %ld (f(n) <= 4n^2 for n >= %ld)\n", k, k);
    return 0;
}
