/* Course: CSC165 Discrete Structures
 * Unit 2.1: Primes and Greatest Common Divisor - Euclidean Algorithm
 * Shows every step of gcd(a, b) = gcd(b, a mod b), the lcm, and
 * relatively prime / pairwise relatively prime checks.
 * Build: gcc -Wall -Wextra -std=c11 ds_euclidean_gcd.c -o ds_euclidean_gcd
 * Run:   ./ds_euclidean_gcd        (no input)
 */
#include <stdio.h>

long gcdTrace(long a, long b) {
    printf("gcd(%ld, %ld):\n", a, b);
    while (b != 0) {
        long r = a % b;
        printf("  %ld = %ld * %ld + %ld\n", a, b, a / b, r);
        a = b;
        b = r;
    }
    printf("  => gcd = %ld\n", a);
    return a;
}

long gcd(long a, long b) { return b == 0 ? a : gcd(b, a % b); }

int main(void) {
    long g = gcdTrace(414, 662);
    printf("lcm(414, 662) = %ld\n\n", 414 / g * 662);
    gcdTrace(287, 91);

    long set[] = {10, 17, 21};
    int pairwise = 1;
    for (int i = 0; i < 3; i++)
        for (int j = i + 1; j < 3; j++)
            if (gcd(set[i], set[j]) != 1) pairwise = 0;
    printf("\n{10, 17, 21} pairwise relatively prime? %s\n", pairwise ? "yes" : "no");
    printf("{10, 19, 24}: gcd(10,24) = %ld so %s\n", gcd(10, 24),
           gcd(10, 24) == 1 ? "yes" : "not pairwise relatively prime");
    return 0;
}
