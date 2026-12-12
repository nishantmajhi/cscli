/* Course: CSC165 Discrete Structures
 * Unit 2.1: Primes - Fundamental Theorem of Arithmetic
 * Writes integers as products of prime powers and uses the
 * factorizations to compute gcd, lcm and the number of divisors.
 * Build: gcc -Wall -Wextra -std=c11 ds_prime_factorization.c -o ds_prime_factorization
 * Run:   ./ds_prime_factorization        (no input)
 */
#include <stdio.h>

#define MAXF 20

/* fills primes p[] and exponents e[]; returns the number of distinct primes */
int factorize(long n, long p[], int e[]) {
    int k = 0;
    for (long d = 2; d * d <= n; d++) {
        if (n % d == 0) {
            p[k] = d;
            e[k] = 0;
            while (n % d == 0) { n /= d; e[k]++; }
            k++;
        }
    }
    if (n > 1) { p[k] = n; e[k] = 1; k++; }   /* leftover prime factor */
    return k;
}

void show(long n) {
    long p[MAXF];
    int e[MAXF];
    int k = factorize(n, p, e);
    long divisors = 1, sigma = 1;
    printf("%8ld = ", n);
    for (int i = 0; i < k; i++) {
        printf("%s%ld", i ? " * " : "", p[i]);
        if (e[i] > 1) printf("^%d", e[i]);
        divisors *= e[i] + 1;
        long pk = 1, s = 0;
        for (int j = 0; j <= e[i]; j++) { s += pk; pk *= p[i]; }
        sigma *= s;
    }
    printf("   (divisors: %ld, sum of divisors: %ld)\n", divisors, sigma);
}

long powl_int(long b, int e) { long r = 1; while (e--) r *= b; return r; }

int main(void) {
    long nums[] = {100, 641, 999, 1001, 7007, 65536, 123456};
    for (int i = 0; i < 7; i++) show(nums[i]);

    /* gcd and lcm from factorizations: min and max of exponents */
    long a = 120, b = 500;
    long pa[MAXF], pb[MAXF];
    int ea[MAXF], eb[MAXF];
    int ka = factorize(a, pa, ea), kb = factorize(b, pb, eb);
    long g = 1, l = 1;
    for (int i = 0; i < ka; i++) {
        int other = 0;
        for (int j = 0; j < kb; j++) if (pb[j] == pa[i]) other = eb[j];
        g *= powl_int(pa[i], ea[i] < other ? ea[i] : other);
        l *= powl_int(pa[i], ea[i] > other ? ea[i] : other);
    }
    for (int j = 0; j < kb; j++) {        /* primes only in b */
        int inA = 0;
        for (int i = 0; i < ka; i++) if (pa[i] == pb[j]) inA = 1;
        if (!inA) l *= powl_int(pb[j], eb[j]);
    }
    printf("\ngcd(%ld, %ld) = %ld, lcm = %ld, gcd*lcm = %ld = a*b = %ld\n", a, b, g, l, g * l, a * b);
    return 0;
}
