/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Decision Making (if-else) with math.h
 * Roots of a quadratic equation ax^2 + bx + c = 0 for real, equal and
 * imaginary cases.
 * Build: gcc -Wall -Wextra -std=c11 quadratic_roots.c -o quadratic_roots -lm
 * Run:   ./quadratic_roots        (no input; three sample equations)
 */
#include <stdio.h>
#include <math.h>

void solve(double a, double b, double c) {
    printf("%.0fx^2 + %.0fx + %.0f = 0\n", a, b, c);
    double d = b * b - 4 * a * c;          /* discriminant */
    if (d > 0) {
        double r1 = (-b + sqrt(d)) / (2 * a);
        double r2 = (-b - sqrt(d)) / (2 * a);
        printf("  Real and distinct roots: %.3f, %.3f\n", r1, r2);
    } else if (d == 0) {
        printf("  Real and equal roots: %.3f\n", -b / (2 * a));
    } else {
        double real = -b / (2 * a), imag = sqrt(-d) / (2 * a);
        printf("  Imaginary roots: %.3f + %.3fi, %.3f - %.3fi\n", real, imag, real, imag);
    }
}

int main(void) {
    solve(1, -5, 6);
    solve(1, 4, 4);
    solve(2, 2, 5);
    return 0;
}
