/* Course: CSC165 Discrete Structures
 * Unit 2.1: Primes; Unit 5.2: Randomized Algorithms
 * Primality by trial division up to sqrt(n), the probabilistic Fermat
 * test (fooled by Carmichael numbers like 561), and Miller-Rabin.
 * Build: gcc -Wall -Wextra -std=c11 ds_primality_testing.c -o ds_primality_testing
 * Run:   ./ds_primality_testing        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef unsigned long long u64;

int trialDivision(u64 n) {
    if (n < 2) return 0;
    for (u64 d = 2; d * d <= n; d++)
        if (n % d == 0) return 0;
    return 1;
}

u64 mulMod(u64 a, u64 b, u64 m) { return (u64)((unsigned __int128)a * b % m); }

u64 powMod(u64 base, u64 exp, u64 m) {
    u64 result = 1;
    base %= m;
    while (exp > 0) {
        if (exp & 1) result = mulMod(result, base, m);
        base = mulMod(base, base, m);
        exp >>= 1;
    }
    return result;
}

/* Fermat: if n is prime then a^(n-1) = 1 (mod n) for every a coprime to n */
int fermatTest(u64 n, int rounds) {
    if (n < 4) return n == 2 || n == 3;
    for (int i = 0; i < rounds; i++) {
        u64 a = 2 + (u64)rand() % (n - 3);
        if (powMod(a, n - 1, n) != 1) return 0;   /* definitely composite */
    }
    return 1;                                     /* probably prime */
}

/* Miller-Rabin: write n-1 = 2^s * d and look for a witness */
int millerRabin(u64 n, int rounds) {
    if (n < 4) return n == 2 || n == 3;
    if (n % 2 == 0) return 0;
    u64 d = n - 1;
    int s = 0;
    while (d % 2 == 0) { d /= 2; s++; }
    for (int i = 0; i < rounds; i++) {
        u64 a = 2 + (u64)rand() % (n - 3);
        u64 x = powMod(a, d, n);
        if (x == 1 || x == n - 1) continue;
        int composite = 1;
        for (int r = 1; r < s; r++) {
            x = mulMod(x, x, n);
            if (x == n - 1) { composite = 0; break; }
        }
        if (composite) return 0;
    }
    return 1;
}

int main(void) {
    srand(2024);                      /* fixed seed: reproducible output */
    u64 tests[] = {2, 17, 91, 97, 561, 1105, 7919, 1000003, 2147483647ULL};
    int k = sizeof tests / sizeof tests[0];
    printf("%12s %8s %8s %8s\n", "n", "trial", "fermat", "miller");
    for (int i = 0; i < k; i++)
        printf("%12llu %8s %8s %8s\n", tests[i],
               trialDivision(tests[i]) ? "prime" : "comp",
               fermatTest(tests[i], 5) ? "prime?" : "comp",
               millerRabin(tests[i], 5) ? "prime?" : "comp");

    /* Base-2 Fermat test on a Carmichael number: 2^560 mod 561 */
    printf("\n2^560 mod 561 = %llu  (561 = 3*11*17 passes base 2: a Carmichael number)\n",
           powMod(2, 560, 561));
    return 0;
}
