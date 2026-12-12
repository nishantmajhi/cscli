/* Course: CSC165 Discrete Structures
 * Unit 1.1 / 5.1: Inclusion-Exclusion Principle
 * Counts integers in 1..N divisible by at least one of several numbers,
 * by the inclusion-exclusion formula over all subsets, and checks it
 * against a brute-force count.
 * Build: gcc -Wall -Wextra -std=c11 ds_inclusion_exclusion.c -o ds_inclusion_exclusion
 * Run:   ./ds_inclusion_exclusion        (no input)
 */
#include <stdio.h>

long gcd(long a, long b) { return b == 0 ? a : gcd(b, a % b); }
long lcm(long a, long b) { return a / gcd(a, b) * b; }

int main(void) {
    long N = 1000;
    long d[] = {2, 3, 5, 7};
    int k = 4;

    /* |A1 u ... u Ak| = sum |Ai| - sum |Ai n Aj| + sum |Ai n Aj n Al| - ... */
    long total = 0;
    for (int mask = 1; mask < (1 << k); mask++) {
        long l = 1;
        int bits = 0;
        for (int i = 0; i < k; i++)
            if (mask & (1 << i)) { l = lcm(l, d[i]); bits++; }
        long term = N / l;                       /* |intersection| */
        total += (bits % 2 == 1) ? term : -term; /* odd: add, even: subtract */
        printf("  %s floor(%ld/%ld) = %ld  (subset size %d)\n",
               bits % 2 ? "+" : "-", N, l, term, bits);
    }

    long brute = 0;
    for (long x = 1; x <= N; x++)
        for (int i = 0; i < k; i++)
            if (x % d[i] == 0) { brute++; break; }

    printf("Integers in 1..%ld divisible by 2, 3, 5 or 7:\n", N);
    printf("  inclusion-exclusion = %ld\n  brute force         = %ld\n", total, brute);
    printf("Not divisible by any of them: %ld\n", N - total);

    /* Classic two-set example: |A u B| = |A| + |B| - |A n B| */
    int students = 50, cs = 30, math = 25, both = 12;
    printf("\nOf %d students, %d take CS, %d take Math, %d both:\n", students, cs, math, both);
    printf("  take at least one = %d, take neither = %d\n", cs + math - both,
           students - (cs + math - both));
    return 0;
}
