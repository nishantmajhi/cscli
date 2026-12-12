/* Course: CSC165 Discrete Structures
 * Unit 5.1: Basics of Counting, Permutations and Combinations,
 * Binomial Coefficients, Counting Subsets
 * nPr, nCr (multiplicative and Pascal's identity), Pascal's triangle,
 * the binomial theorem, and sum and product rule examples.
 * Build: gcc -Wall -Wextra -std=c11 ds_permutations_combinations.c -o ds_permutations_combinations
 * Run:   ./ds_permutations_combinations        (no input)
 */
#include <stdio.h>

typedef unsigned long long u64;

u64 nPr(int n, int r) {               /* n(n-1)...(n-r+1) */
    u64 p = 1;
    for (int i = 0; i < r; i++) p *= (u64)(n - i);
    return p;
}

u64 nCr(int n, int r) {               /* builds C(n,i) step by step, stays exact */
    if (r > n - r) r = n - r;
    u64 c = 1;
    for (int i = 1; i <= r; i++) c = c * (u64)(n - r + i) / (u64)i;
    return c;
}

int main(void) {
    printf("Product rule: license plates with 3 letters then 3 digits = %llu\n",
           26ULL * 26 * 26 * 10 * 10 * 10);
    printf("Sum rule: choose a project from 23 + 15 + 19 = %d options\n", 23 + 15 + 19);
    printf("Bit strings of length 8: 2^8 = %d; subsets of a 10-set: 2^10 = %d\n\n", 1 << 8, 1 << 10);

    printf("P(10,3) = %llu  (ordered podium of 3 among 10 runners)\n", nPr(10, 3));
    printf("P(5,5)  = %llu  (= 5!)\n", nPr(5, 5));
    printf("C(10,3) = %llu  (committees of 3 from 10)\n", nCr(10, 3));
    printf("C(52,5) = %llu  (poker hands)\n", nCr(52, 5));
    printf("2-element subsets of a 20-set: C(20,2) = %llu\n\n", nCr(20, 2));

    /* Pascal's triangle by Pascal's identity C(n,k) = C(n-1,k-1) + C(n-1,k) */
    u64 T[11][11] = {{0}};
    printf("Pascal's triangle:\n");
    for (int n = 0; n <= 10; n++) {
        T[n][0] = T[n][n] = 1;
        for (int k = 1; k < n; k++) T[n][k] = T[n - 1][k - 1] + T[n - 1][k];
        printf("%*s", (10 - n) * 2, "");
        u64 rowSum = 0;
        for (int k = 0; k <= n; k++) { printf("%4llu", T[n][k]); rowSum += T[n][k]; }
        printf("   sum=%llu\n", rowSum);   /* row sum = 2^n */
    }

    /* Binomial theorem: (x + y)^5 coefficients, and evaluate at x=2, y=3 */
    printf("\n(x + y)^5 = ");
    long val = 0, xp, yp;
    for (int k = 0; k <= 5; k++) {
        printf("%s%llu x^%d y^%d", k ? " + " : "", nCr(5, k), 5 - k, k);
        xp = 1; yp = 1;
        for (int i = 0; i < 5 - k; i++) xp *= 2;
        for (int i = 0; i < k; i++) yp *= 3;
        val += (long)nCr(5, k) * xp * yp;
    }
    printf("\nAt x=2, y=3: %ld (= 5^5 = 3125)\n", val);
    return 0;
}
