/* Course: CSC165 Discrete Structures
 * Unit 2.1: Applications of Number Theory - Linear Congruences
 * Solves ax = b (mod m): there are gcd(a, m) solutions when the gcd
 * divides b, found with the modular inverse; checks by substitution.
 * Build: gcc -Wall -Wextra -std=c11 ds_linear_congruence.c -o ds_linear_congruence
 * Run:   ./ds_linear_congruence        (no input)
 */
#include <stdio.h>

long extGcd(long a, long b, long *x, long *y) {   /* recursive version */
    if (b == 0) { *x = 1; *y = 0; return a; }
    long x1, y1;
    long g = extGcd(b, a % b, &x1, &y1);
    *x = y1;
    *y = x1 - (a / b) * y1;
    return g;
}

void solve(long a, long b, long m) {
    long x, y;
    long g = extGcd(a, m, &x, &y);
    printf("%ldx = %ld (mod %ld): ", a, b, m);
    if (b % g != 0) {
        printf("no solution (gcd %ld does not divide %ld)\n", g, b);
        return;
    }
    /* reduce to (a/g)x = (b/g) mod (m/g); x is the inverse of a/g */
    long mg = m / g;
    long x0 = ((x * (b / g)) % mg + mg) % mg;
    printf("%ld solution(s) mod %ld:", g, m);
    for (long k = 0; k < g; k++) {
        long sol = x0 + k * mg;
        printf(" x=%ld [check %ld*%ld mod %ld = %ld]", sol, a, sol, m, a * sol % m);
    }
    printf("\n");
}

int main(void) {
    solve(3, 4, 7);
    solve(4, 5, 9);
    solve(6, 4, 10);
    solve(6, 5, 10);
    solve(17, 9, 276);
    return 0;
}
