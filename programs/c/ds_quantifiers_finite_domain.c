/* Course: CSC165 Discrete Structures
 * Unit 3.1: Predicates and Quantifiers, Negation of Quantified
 * Statements, Nested Quantifiers
 * Over a finite domain, "for all" is a loop that looks for a
 * counterexample and "there exists" is a loop that looks for a witness.
 * Build: gcc -Wall -Wextra -std=c11 ds_quantifiers_finite_domain.c -o ds_quantifiers_finite_domain
 * Run:   ./ds_quantifiers_finite_domain        (no input)
 */
#include <stdio.h>

#define LO -5
#define HI 5

int P(int x) { return x * x >= 0; }          /* x^2 >= 0 */
int Q(int x) { return x * x == 4; }          /* x^2 = 4  */
int R(int x) { return x > 3; }

int forAll(int (*pred)(int)) {
    for (int x = LO; x <= HI; x++)
        if (!pred(x)) { printf("    counterexample x = %d\n", x); return 0; }
    return 1;
}

int exists(int (*pred)(int)) {
    for (int x = LO; x <= HI; x++)
        if (pred(x)) { printf("    witness x = %d\n", x); return 1; }
    return 0;
}

int main(void) {
    printf("Domain: integers %d..%d\n", LO, HI);
    printf("forall x (x^2 >= 0): \n"); printf("  -> %s\n", forAll(P) ? "true" : "false");
    printf("forall x (x^2 = 4): \n");  printf("  -> %s\n", forAll(Q) ? "true" : "false");
    printf("exists x (x^2 = 4): \n");  printf("  -> %s\n", exists(Q) ? "true" : "false");
    printf("exists x (x > 3): \n");    printf("  -> %s\n", exists(R) ? "true" : "false");

    /* Negation: ~forall x R(x) == exists x ~R(x) */
    int lhs = 1, rhs = 0;
    for (int x = LO; x <= HI; x++) { if (!R(x)) lhs = 0; if (!R(x)) rhs = 1; }
    printf("\n~forall x R(x) = %s, exists x ~R(x) = %s (De Morgan for quantifiers)\n",
           !lhs ? "true" : "false", rhs ? "true" : "false");

    /* Nested quantifiers: order matters */
    int ae = 1;   /* forall x exists y (x + y = 0) */
    for (int x = LO; x <= HI; x++) {
        int found = 0;
        for (int y = LO; y <= HI; y++) if (x + y == 0) found = 1;
        if (!found) ae = 0;
    }
    int ea = 0;   /* exists y forall x (x + y = 0) */
    for (int y = LO; y <= HI; y++) {
        int all = 1;
        for (int x = LO; x <= HI; x++) if (x + y != 0) all = 0;
        if (all) ea = 1;
    }
    printf("forall x exists y (x + y = 0): %s\n", ae ? "true" : "false");
    printf("exists y forall x (x + y = 0): %s\n", ea ? "true" : "false");

    int ee = 0;   /* exists x exists y (x * y = 6 and x < y) */
    for (int x = LO; x <= HI; x++)
        for (int y = LO; y <= HI; y++)
            if (x * y == 6 && x < y && !ee) { ee = 1; printf("exists x,y (xy = 6, x < y): x=%d y=%d\n", x, y); }
    return 0;
}
