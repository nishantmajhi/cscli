/* Course: CSC165 Discrete Structures
 * Unit 5.2: Probability Calculation in Hashing
 * For k keys hashed uniformly into m slots: P(no collision), expected
 * number of empty slots m(1-1/m)^k, expected colliding pairs C(k,2)/m,
 * and keys needed for a 50% collision chance; compared with simulation.
 * Build: gcc -Wall -Wextra -std=c11 ds_hashing_probability.c -o ds_hashing_probability -lm
 * Run:   ./ds_hashing_probability        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

int main(void) {
    int m = 100;
    printf("Hash table with m = %d slots\n", m);
    printf("%4s %12s %14s %14s %12s\n", "k", "P(no coll.)", "E[empty]", "E[pairs]", "sim P(coll)");
    srand(1);
    for (int k = 5; k <= 40; k += 5) {
        double pNo = 1;
        for (int i = 0; i < k; i++) pNo *= (double)(m - i) / m;   /* i-th key misses all used slots */
        double empty = m * pow(1 - 1.0 / m, k);
        double pairs = k * (k - 1) / 2.0 / m;

        int trials = 20000, coll = 0, used[100];
        for (int t = 0; t < trials; t++) {
            memset(used, 0, sizeof used);
            for (int i = 0; i < k; i++) {
                int h = rand() % m;
                if (used[h]++) { coll++; break; }
            }
        }
        printf("%4d %12.4f %14.2f %14.2f %12.4f\n", k, pNo, empty, pairs, (double)coll / trials);
    }

    int k = 0;
    double pNo = 1;
    while (pNo > 0.5) { pNo *= (double)(m - k) / m; k++; }
    printf("Keys needed for P(collision) >= 0.5 with m=%d: %d (about sqrt(2 m ln 2) = %.1f)\n",
           m, k, sqrt(2 * m * log(2)));

    /* Probability a given slot receives exactly j of k keys (binomial) */
    k = 50;
    printf("\nk=%d keys, m=%d: P(a fixed slot holds j keys)\n", k, m);
    for (int j = 0; j <= 3; j++) {
        double c = 1;
        for (int i = 1; i <= j; i++) c = c * (k - j + i) / i;
        printf("  j=%d: %.4f\n", j, c * pow(1.0 / m, j) * pow(1 - 1.0 / m, k - j));
    }
    return 0;
}
