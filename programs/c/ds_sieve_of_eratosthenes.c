/* Course: CSC165 Discrete Structures
 * Unit 2.1: Primes - Sieve of Eratosthenes
 * Finds all primes up to N by crossing out multiples, and compares the
 * count pi(N) with the estimate N / ln N (Prime Number Theorem).
 * Build: gcc -Wall -Wextra -std=c11 ds_sieve_of_eratosthenes.c -o ds_sieve_of_eratosthenes -lm
 * Run:   ./ds_sieve_of_eratosthenes        (no input)
 */
#include <stdio.h>
#include <math.h>
#include <string.h>

#define N 100000

static char composite[N + 1];

int main(void) {
    memset(composite, 0, sizeof composite);
    composite[0] = composite[1] = 1;
    for (long p = 2; p * p <= N; p++)
        if (!composite[p])
            for (long m = p * p; m <= N; m += p)   /* smaller multiples already crossed */
                composite[m] = 1;

    printf("Primes up to 100:\n");
    for (int i = 2; i <= 100; i++)
        if (!composite[i]) printf("%d ", i);
    printf("\n\n%8s %8s %10s\n", "x", "pi(x)", "x/ln x");
    int count = 0;
    for (int i = 2, next = 10; i <= N; i++) {
        if (!composite[i]) count++;
        if (i == next) {
            printf("%8d %8d %10.1f\n", i, count, i / log(i));
            next *= 10;
        }
    }
    /* Twin primes below 200 */
    printf("\nTwin primes below 200: ");
    for (int i = 2; i + 2 < 200; i++)
        if (!composite[i] && !composite[i + 2]) printf("(%d,%d) ", i, i + 2);
    printf("\n");
    return 0;
}
