/* Course: CSC165 Discrete Structures
 * Unit 2.1: Integers and Algorithms - Modular Exponentiation
 * Computes b^n mod m by repeated squaring using the binary expansion
 * of n (fast), traced step by step; also Fermat's little theorem.
 * Build: gcc -Wall -Wextra -std=c11 ds_modular_exponentiation.c -o ds_modular_exponentiation
 * Run:   ./ds_modular_exponentiation        (no input)
 */
#include <stdio.h>

typedef unsigned long long u64;

u64 modPowTrace(u64 b, u64 n, u64 m) {
    u64 x = 1, power = b % m;
    printf("Computing %llu^%llu mod %llu\n", b, n, m);
    printf("%4s %5s %8s %8s\n", "bit", "i", "x", "power");
    for (int i = 0; n > 0; i++, n >>= 1) {
        if (n & 1)
            x = x * power % m;           /* bit is 1: multiply into result */
        printf("%4llu %5d %8llu %8llu\n", n & 1, i, x, power);
        power = power * power % m;       /* b^(2^(i+1)) mod m */
    }
    printf("  => %llu\n\n", x);
    return x;
}

u64 modPow(u64 b, u64 n, u64 m) {
    u64 x = 1;
    b %= m;
    while (n) {
        if (n & 1) x = x * b % m;
        b = b * b % m;
        n >>= 1;
    }
    return x;
}

int main(void) {
    modPowTrace(3, 644, 645);            /* Rosen's textbook example: 36 */
    modPowTrace(7, 222, 1000);

    /* Naive repeated multiplication gives the same answer, more slowly */
    u64 naive = 1;
    for (int i = 0; i < 644; i++) naive = naive * 3 % 645;
    printf("Naive 3^644 mod 645 = %llu (644 multiplications vs ~20)\n\n", naive);

    /* Fermat's little theorem: a^(p-1) = 1 (mod p) for prime p */
    u64 p = 101;
    printf("Fermat: a^(p-1) mod p for p = %llu:", p);
    for (u64 a = 2; a <= 6; a++) printf(" %llu", modPow(a, p - 1, p));
    printf("\n");
    printf("So 7^222 mod 11 = 7^(222 mod 10) mod 11 = %llu (direct: %llu)\n",
           modPow(7, 222 % 10, 11), modPow(7, 222, 11));
    return 0;
}
