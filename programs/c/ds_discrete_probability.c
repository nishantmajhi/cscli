/* Course: CSC165 Discrete Structures
 * Unit 5.2: Discrete Probability, Probability Theory, Expected Value
 * and Variance
 * Exact probabilities by counting outcomes (two dice), conditional
 * probability, Bernoulli trials / binomial distribution, expected
 * value and variance, and a simulation that approaches the exact values.
 * Build: gcc -Wall -Wextra -std=c11 ds_discrete_probability.c -o ds_discrete_probability -lm
 * Run:   ./ds_discrete_probability        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

double C(int n, int r) {
    double c = 1;
    for (int i = 1; i <= r; i++) c = c * (n - r + i) / i;
    return c;
}

int main(void) {
    /* Sum of two dice: count favourable outcomes out of 36 */
    int ways[13] = {0};
    for (int a = 1; a <= 6; a++)
        for (int b = 1; b <= 6; b++) ways[a + b]++;
    double E = 0, E2 = 0;
    printf("Sum  ways  P(sum)\n");
    for (int s = 2; s <= 12; s++) {
        double p = ways[s] / 36.0;
        printf("%3d  %4d  %.4f\n", s, ways[s], p);
        E += s * p;
        E2 += s * s * p;
    }
    printf("E(X) = %.4f, V(X) = E(X^2) - E(X)^2 = %.4f\n\n", E, E2 - E * E);

    /* Conditional probability: P(sum = 8 | first die is even) */
    int evenFirst = 0, both = 0;
    for (int a = 1; a <= 6; a++)
        for (int b = 1; b <= 6; b++)
            if (a % 2 == 0) { evenFirst++; if (a + b == 8) both++; }
    printf("P(sum=8 | first even) = %d/%d = %.4f\n\n", both, evenFirst, (double)both / evenFirst);

    /* Binomial distribution: 10 tosses of a coin with p = 0.6 */
    int n = 10;
    double p = 0.6, mean = 0;
    printf("Binomial n=10, p=0.6:\n");
    for (int k = 0; k <= n; k++) {
        double pk = C(n, k) * pow(p, k) * pow(1 - p, n - k);
        mean += k * pk;
        printf("  P(X=%2d) = %.4f\n", k, pk);
    }
    printf("  mean = %.2f (np = %.2f), variance np(1-p) = %.2f\n\n", mean, n * p, n * p * (1 - p));

    /* Simulation (law of large numbers) */
    srand(42);
    int trials = 100000, sevens = 0;
    for (int t = 0; t < trials; t++)
        if ((rand() % 6 + 1) + (rand() % 6 + 1) == 7) sevens++;
    printf("Simulated P(sum=7) over %d rolls = %.4f (exact %.4f)\n", trials,
           (double)sevens / trials, 6 / 36.0);

    /* Birthday problem */
    double q = 1;
    for (int k = 1; k <= 23; k++) q *= (365.0 - (k - 1)) / 365;
    printf("P(two of 23 people share a birthday) = %.4f\n", 1 - q);
    return 0;
}
