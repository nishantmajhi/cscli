/* Course: CSC211 Data Structures and Algorithms
 * Unit 5: Lists - application of linked lists (polynomial arithmetic)
 * Each term (coefficient, exponent) is a node kept in decreasing order
 * of exponent; addition merges the two lists, multiplication combines
 * every pair of terms.
 * Build: gcc -Wall -Wextra -std=c11 dsa_polynomial_addition.c -o dsa_polynomial_addition
 * Run:   ./dsa_polynomial_addition        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Term { int coef, exp; struct Term *next; } Term;

/* Insert keeping exponents in decreasing order, combining like terms */
void addTerm(Term **poly, int coef, int exp) {
    if (coef == 0) return;
    Term **pp = poly;
    while (*pp && (*pp)->exp > exp) pp = &(*pp)->next;
    if (*pp && (*pp)->exp == exp) {
        (*pp)->coef += coef;
        if ((*pp)->coef == 0) { Term *t = *pp; *pp = t->next; free(t); }
        return;
    }
    Term *t = malloc(sizeof *t);
    t->coef = coef; t->exp = exp; t->next = *pp;
    *pp = t;
}

Term *add(const Term *a, const Term *b) {
    Term *result = NULL, **tail = &result;
    while (a || b) {                      /* merge like two sorted lists */
        int coef, exp;
        if (b == NULL || (a && a->exp > b->exp)) { coef = a->coef; exp = a->exp; a = a->next; }
        else if (a == NULL || b->exp > a->exp)   { coef = b->coef; exp = b->exp; b = b->next; }
        else { coef = a->coef + b->coef; exp = a->exp; a = a->next; b = b->next; }
        if (coef != 0) {
            Term *t = malloc(sizeof *t);
            t->coef = coef; t->exp = exp; t->next = NULL;
            *tail = t;
            tail = &t->next;
        }
    }
    return result;
}

Term *multiply(const Term *a, const Term *b) {
    Term *result = NULL;
    for (; a; a = a->next)
        for (const Term *q = b; q; q = q->next) addTerm(&result, a->coef * q->coef, a->exp + q->exp);
    return result;
}

void print(const char *name, const Term *p) {
    printf("%s = ", name);
    if (!p) printf("0");
    for (int first = 1; p; p = p->next, first = 0) {
        int c = p->coef;
        if (!first) { printf(c < 0 ? " - " : " + "); if (c < 0) c = -c; }
        else if (c < 0) { printf("-"); c = -c; }
        if (c != 1 || p->exp == 0) printf("%d", c);
        if (p->exp > 0) printf("x");
        if (p->exp > 1) printf("^%d", p->exp);
    }
    printf("\n");
}

void freePoly(Term *p) { while (p) { Term *t = p; p = p->next; free(t); } }

int main(void) {
    Term *p1 = NULL, *p2 = NULL;
    addTerm(&p1, 5, 4); addTerm(&p1, 3, 2); addTerm(&p1, -2, 1); addTerm(&p1, 7, 0);
    addTerm(&p2, 4, 3); addTerm(&p2, -3, 2); addTerm(&p2, 2, 1); addTerm(&p2, 1, 0);
    print("P1     ", p1);
    print("P2     ", p2);
    Term *sum = add(p1, p2);
    print("P1 + P2", sum);
    Term *prod = multiply(p1, p2);
    print("P1 * P2", prod);
    freePoly(p1); freePoly(p2); freePoly(sum); freePoly(prod);
    return 0;
}
