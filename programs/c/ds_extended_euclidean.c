/* Course: CSC165 Discrete Structures
 * Unit 2.1: Extended Euclidean Algorithm
 * Finds Bezout coefficients s, t with gcd(a, b) = s*a + t*b, printed as a
 * table of the iterations, and uses them for the modular inverse.
 * Build: gcc -Wall -Wextra -std=c11 ds_extended_euclidean.c -o ds_extended_euclidean
 * Run:   ./ds_extended_euclidean        (no input)
 */
#include <stdio.h>

/* Iterative version keeping (r, s, t) with r = s*a + t*b invariant */
long extendedGcd(long a, long b, long *s, long *t) {
    long r0 = a, r1 = b, s0 = 1, s1 = 0, t0 = 0, t1 = 1;
    printf("%6s %6s %6s %6s\n", "q", "r", "s", "t");
    printf("%6s %6ld %6ld %6ld\n", "-", r0, s0, t0);
    printf("%6s %6ld %6ld %6ld\n", "-", r1, s1, t1);
    while (r1 != 0) {
        long q = r0 / r1, tmp;
        tmp = r0 - q * r1; r0 = r1; r1 = tmp;
        tmp = s0 - q * s1; s0 = s1; s1 = tmp;
        tmp = t0 - q * t1; t0 = t1; t1 = tmp;
        printf("%6ld %6ld %6ld %6ld\n", q, r1, s1, t1);
    }
    *s = s0;
    *t = t0;
    return r0;
}

/* Inverse of a modulo m exists only if gcd(a, m) = 1 */
long modInverse(long a, long m) {
    long s, t;
    printf("Finding inverse of %ld mod %ld\n", a, m);
    if (extendedGcd(a, m, &s, &t) != 1) return -1;
    return ((s % m) + m) % m;
}

int main(void) {
    long s, t;
    long a = 252, b = 198;
    long g = extendedGcd(a, b, &s, &t);
    printf("gcd(%ld, %ld) = %ld = (%ld)*%ld + (%ld)*%ld\n\n", a, b, g, s, a, t, b);

    long inv = modInverse(3, 7);
    printf("3^-1 mod 7 = %ld  (check: 3*%ld mod 7 = %ld)\n\n", inv, inv, 3 * inv % 7);

    inv = modInverse(101, 4620);
    printf("101^-1 mod 4620 = %ld  (check: %ld)\n\n", inv, 101 * inv % 4620);

    inv = modInverse(6, 9);
    printf("6^-1 mod 9: %s\n", inv < 0 ? "does not exist (gcd != 1)" : "exists");
    return 0;
}
