/* Course: CSC211 Data Structures and Algorithms
 * Unit 1.1: Data Types, Data Structure and Abstract Data Type
 * A Rational number ADT: the user sees only the operations (create,
 * add, multiply, equal, print); the representation is hidden behind them.
 * Build: gcc -Wall -Wextra -std=c11 dsa_abstract_data_type.c -o dsa_abstract_data_type
 * Run:   ./dsa_abstract_data_type        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

/* ---- ADT interface ---- */
typedef struct { long num, den; } Rational;
Rational makeRational(long n, long d);
Rational addRational(Rational a, Rational b);
Rational mulRational(Rational a, Rational b);
int equalRational(Rational a, Rational b);
void printRational(Rational r);

/* ---- ADT implementation ---- */
static long gcd(long a, long b) { return b == 0 ? labs(a) : gcd(b, a % b); }

Rational makeRational(long n, long d) {    /* precondition: d != 0 */
    if (d < 0) { n = -n; d = -d; }        /* keep the sign in the numerator */
    long g = gcd(n, d);
    if (g == 0) g = 1;
    Rational r = {n / g, d / g};          /* always stored in lowest terms */
    return r;
}
Rational addRational(Rational a, Rational b) { return makeRational(a.num * b.den + b.num * a.den, a.den * b.den); }
Rational mulRational(Rational a, Rational b) { return makeRational(a.num * b.num, a.den * b.den); }
int equalRational(Rational a, Rational b) { return a.num == b.num && a.den == b.den; }
void printRational(Rational r) { if (r.den == 1) printf("%ld", r.num); else printf("%ld/%ld", r.num, r.den); }

/* ---- client code uses only the interface ---- */
int main(void) {
    Rational a = makeRational(1, 2), b = makeRational(3, 4), c = makeRational(-6, -8);
    printf("a = "); printRational(a);
    printf(", b = "); printRational(b);
    printf(", c = "); printRational(c); printf(" (stored reduced)\n");
    printf("a + b = "); printRational(addRational(a, b)); printf("\n");
    printf("a * b = "); printRational(mulRational(a, b)); printf("\n");
    printf("b == c ? %s\n", equalRational(b, c) ? "yes" : "no");

    Rational h = makeRational(0, 1);          /* harmonic number H5 */
    for (int k = 1; k <= 5; k++) h = addRational(h, makeRational(1, k));
    printf("1 + 1/2 + 1/3 + 1/4 + 1/5 = "); printRational(h); printf("\n");

    printf("\nPrimitive data types and their sizes on this machine:\n");
    printf("  char %zu, int %zu, long %zu, float %zu, double %zu, pointer %zu bytes\n",
           sizeof(char), sizeof(int), sizeof(long), sizeof(float), sizeof(double), sizeof(void *));
    return 0;
}
