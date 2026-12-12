/* Course: CSC165 Discrete Structures
 * Unit 2.1: Applications of Number Theory - Chinese Remainder Theorem
 * Solves x = a_i (mod m_i) for pairwise relatively prime moduli using
 * M_i = M/m_i and y_i = M_i^-1 mod m_i; x = sum a_i M_i y_i mod M.
 * Build: gcc -Wall -Wextra -std=c11 ds_chinese_remainder.c -o ds_chinese_remainder
 * Run:   ./ds_chinese_remainder        (no input)
 */
#include <stdio.h>

long extGcd(long a, long b, long *x, long *y) {
    if (b == 0) { *x = 1; *y = 0; return a; }
    long x1, y1, g = extGcd(b, a % b, &x1, &y1);
    *x = y1;
    *y = x1 - (a / b) * y1;
    return g;
}

long inverse(long a, long m) {
    long x, y;
    extGcd(a % m, m, &x, &y);
    return (x % m + m) % m;
}

long crt(const long a[], const long m[], int n) {
    long M = 1;
    for (int i = 0; i < n; i++) M *= m[i];
    long x = 0;
    printf("%3s %5s %5s %6s %6s\n", "i", "a_i", "m_i", "M_i", "y_i");
    for (int i = 0; i < n; i++) {
        long Mi = M / m[i], yi = inverse(Mi, m[i]);
        printf("%3d %5ld %5ld %6ld %6ld\n", i + 1, a[i], m[i], Mi, yi);
        x = (x + a[i] * Mi % M * yi) % M;
    }
    printf("M = %ld\n", M);
    return x;
}

int main(void) {
    /* Sun-Tsu's puzzle: x = 2 mod 3, x = 3 mod 5, x = 2 mod 7 */
    long a[] = {2, 3, 2}, m[] = {3, 5, 7};
    long x = crt(a, m, 3);
    printf("x = %ld; check: %ld mod 3 = %ld, mod 5 = %ld, mod 7 = %ld\n\n", x, x, x % 3, x % 5, x % 7);

    long a2[] = {1, 2, 3, 4}, m2[] = {5, 7, 9, 11};
    x = crt(a2, m2, 4);
    printf("x = %ld; check:", x);
    for (int i = 0; i < 4; i++) printf(" %ld mod %ld = %ld;", x, m2[i], x % m2[i]);
    printf("\n");
    return 0;
}
