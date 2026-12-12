/* Course: CSC165 Discrete Structures
 * Unit 5.3: Recurrence Relations, Solving Linear Homogeneous and
 * Non-Homogeneous Recurrences
 * Solves a_n = c1 a_(n-1) + c2 a_(n-2) by its characteristic equation
 * (distinct and repeated roots) and checks the closed form against
 * direct iteration; also a non-homogeneous example.
 * Build: gcc -Wall -Wextra -std=c11 ds_recurrence_relations.c -o ds_recurrence_relations -lm
 * Run:   ./ds_recurrence_relations        (no input)
 */
#include <stdio.h>
#include <math.h>

void solve(double c1, double c2, double a0, double a1) {
    printf("a_n = %g a_(n-1) + %g a_(n-2), a0 = %g, a1 = %g\n", c1, c2, a0, a1);
    double disc = c1 * c1 + 4 * c2;          /* r^2 - c1 r - c2 = 0 */
    double r1, r2, A, B;
    int repeated = fabs(disc) < 1e-12;
    if (disc < 0 && !repeated) { printf("  complex roots: not handled here\n"); return; }
    if (!repeated) {
        r1 = (c1 + sqrt(disc)) / 2;
        r2 = (c1 - sqrt(disc)) / 2;
        /* a_n = A r1^n + B r2^n; A + B = a0, A r1 + B r2 = a1 */
        B = (a1 - a0 * r1) / (r2 - r1);
        A = a0 - B;
        printf("  roots r1 = %g, r2 = %g -> a_n = %g*(%g)^n + %g*(%g)^n\n", r1, r2, A, r1, B, r2);
    } else {
        r1 = r2 = c1 / 2;
        /* a_n = (A + B n) r^n; A = a0, (A + B) r = a1 */
        A = a0;
        B = a1 / r1 - A;
        printf("  repeated root r = %g -> a_n = (%g + %g n)(%g)^n\n", r1, A, B, r1);
    }
    double prev = a0, cur = a1;
    printf("   n   iterated   closed form\n");
    for (int n = 0; n <= 10; n++) {
        double it = n == 0 ? a0 : n == 1 ? a1 : 0;
        if (n >= 2) { it = c1 * cur + c2 * prev; prev = cur; cur = it; }
        double cf = repeated ? (A + B * n) * pow(r1, n) : A * pow(r1, n) + B * pow(r2, n);
        printf("  %2d %10.0f %12.2f\n", n, it, cf);
    }
    printf("\n");
}

int main(void) {
    solve(1, 1, 0, 1);      /* Fibonacci: (phi^n - psi^n)/sqrt5 */
    solve(1, 2, 2, 7);      /* Rosen example: a_n = 3*2^n - (-1)^n */
    solve(6, -9, 1, 6);     /* repeated root 3: a_n = (1 + n) 3^n */

    /* Non-homogeneous: a_n = 3 a_(n-1) + 2n, a_1 = 3.
     * Particular solution p_n = -n - 3/2; general a_n = A 3^n - n - 3/2, A = 11/6 */
    printf("a_n = 3a_(n-1) + 2n, a1 = 3; closed form a_n = (11/6) 3^n - n - 3/2\n");
    double a = 3;
    for (int n = 1; n <= 8; n++) {
        if (n > 1) a = 3 * a + 2 * n;
        printf("  n=%d iterated=%.0f closed=%.2f\n", n, a, 11.0 / 6 * pow(3, n) - n - 1.5);
    }
    return 0;
}
