/* Course: CSC165 Discrete Structures
 * Unit 3.1: Propositional Logic - logical connectives and truth tables
 * Prints truth tables for negation, conjunction, disjunction, exclusive
 * or, implication and biconditional, and for a compound proposition.
 * Build: gcc -Wall -Wextra -std=c11 ds_truth_table.c -o ds_truth_table
 * Run:   ./ds_truth_table        (no input)
 */
#include <stdio.h>

int implies(int p, int q) { return !p || q; }   /* p -> q is false only for T -> F */
int iff(int p, int q) { return p == q; }

char tf(int v) { return v ? 'T' : 'F'; }

int main(void) {
    printf(" p q | ~p  p^q  pvq  p(+)q  p->q  p<->q\n");
    printf("-----+----------------------------------\n");
    for (int p = 1; p >= 0; p--)
        for (int q = 1; q >= 0; q--)
            printf(" %c %c |  %c    %c    %c     %c     %c     %c\n", tf(p), tf(q), tf(!p),
                   tf(p && q), tf(p || q), tf(p ^ q), tf(implies(p, q)), tf(iff(p, q)));

    /* Compound proposition (p v ~q) -> (p ^ r) */
    printf("\n p q r | p v ~q | p ^ r | (p v ~q) -> (p ^ r)\n");
    for (int v = 7; v >= 0; v--) {
        int p = (v >> 2) & 1, q = (v >> 1) & 1, r = v & 1;
        int left = p || !q, right = p && r;
        printf(" %c %c %c |   %c    |   %c   |        %c\n", tf(p), tf(q), tf(r), tf(left),
               tf(right), tf(implies(left, right)));
    }

    /* Converse, inverse and contrapositive of p -> q */
    printf("\n p q | p->q  q->p(converse)  ~p->~q(inverse)  ~q->~p(contrapositive)\n");
    for (int p = 1; p >= 0; p--)
        for (int q = 1; q >= 0; q--)
            printf(" %c %c |  %c          %c                 %c                  %c\n", tf(p), tf(q),
                   tf(implies(p, q)), tf(implies(q, p)), tf(implies(!p, !q)), tf(implies(!q, !p)));
    printf("p->q always matches its contrapositive; the converse matches the inverse.\n");
    return 0;
}
