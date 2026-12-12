/* Course: CSC165 Discrete Structures
 * Unit 3.2: Proof Methods - Exhaustive Proof, Proof by Cases,
 * Counterexamples (and why testing cases is not a general proof)
 * Build: gcc -Wall -Wextra -std=c11 ds_proof_methods.c -o ds_proof_methods
 * Run:   ./ds_proof_methods        (no input)
 */
#include <stdio.h>

int isPrime(long n) {
    if (n < 2) return 0;
    for (long d = 2; d * d <= n; d++) if (n % d == 0) return 0;
    return 1;
}

int main(void) {
    /* Exhaustive proof: (n+1)^3 >= 3^n for positive integers n <= 4 */
    printf("Exhaustive proof that (n+1)^3 >= 3^n for n = 1..4:\n");
    int ok = 1;
    for (int n = 1, p3 = 3; n <= 4; n++, p3 *= 3) {
        int lhs = (n + 1) * (n + 1) * (n + 1);
        printf("  n=%d: %d >= %d %s\n", n, lhs, p3, lhs >= p3 ? "ok" : "FAILS");
        if (lhs < p3) ok = 0;
    }
    printf("  => %s (and it fails for n=5: 216 < 243)\n\n", ok ? "proved" : "not proved");

    /* Proof by cases: n^2 mod 4 is 0 or 1 (cases n even / n odd) */
    printf("Proof by cases: n^2 mod 4 is 0 (n even) or 1 (n odd)\n");
    for (int r = 0; r < 4; r++)   /* n mod 4 decides n^2 mod 4: 4 cases cover all n */
        printf("  n = 4k+%d: n^2 mod 4 = %d\n", r, (r * r) % 4);

    /* Direct proof illustrated: the sum of two odd numbers is even */
    printf("\nDirect proof check (2a+1)+(2b+1) = 2(a+b+1):");
    int allEven = 1;
    for (int a = -50; a <= 50; a++)
        for (int b = -50; b <= 50; b++)
            if (((2 * a + 1) + (2 * b + 1)) % 2 != 0) allEven = 0;
    printf(" %s for all tested odd pairs\n", allEven ? "even" : "not even");

    /* Counterexample: "n^2 + n + 41 is prime for every n" (Euler) */
    printf("\nConjecture: n^2 + n + 41 is always prime.\n");
    for (long n = 0; n < 100; n++)
        if (!isPrime(n * n + n + 41)) {
            printf("  holds for n = 0..%ld, counterexample n = %ld: %ld = 41 * %ld\n",
                   n - 1, n, n * n + n + 41, (n * n + n + 41) / 41);
            break;
        }

    /* Proof by contraposition idea: if n^2 is even then n is even
     * (contrapositive: if n is odd then n^2 is odd) */
    printf("\nContrapositive check: odd n gives odd n^2 for n=1..99: ");
    int contra = 1;
    for (int n = 1; n < 100; n += 2) if ((n * n) % 2 == 0) contra = 0;
    printf("%s\n", contra ? "true" : "false");
    return 0;
}
