/* Course: CSC165 Discrete Structures
 * Unit 3.1: Propositional Equivalences - tautology, contradiction,
 * contingency, logical equivalence, and checking rules of inference.
 * Each formula is a C function of an assignment; all 2^n rows are tried.
 * Build: gcc -Wall -Wextra -std=c11 ds_propositional_equivalence.c -o ds_propositional_equivalence
 * Run:   ./ds_propositional_equivalence        (no input)
 */
#include <stdio.h>

typedef int (*Formula)(const int v[]);   /* v[0]=p, v[1]=q, v[2]=r */

int imp(int a, int b) { return !a || b; }

int f_excludedMiddle(const int v[]) { return v[0] || !v[0]; }
int f_contradiction(const int v[])  { return v[0] && !v[0]; }
int f_contingency(const int v[])    { return imp(v[0], v[1]); }
/* De Morgan: ~(p ^ q) and ~p v ~q */
int f_dm1(const int v[]) { return !(v[0] && v[1]); }
int f_dm2(const int v[]) { return !v[0] || !v[1]; }
/* Distributive: p v (q ^ r) and (p v q) ^ (p v r) */
int f_d1(const int v[]) { return v[0] || (v[1] && v[2]); }
int f_d2(const int v[]) { return (v[0] || v[1]) && (v[0] || v[2]); }
/* p -> q and ~p v q */
int f_i1(const int v[]) { return imp(v[0], v[1]); }
int f_i2(const int v[]) { return !v[0] || v[1]; }
/* p -> q and q -> p (not equivalent) */
int f_c1(const int v[]) { return imp(v[1], v[0]); }
/* Rules of inference written as implications that must be tautologies */
int modusPonens(const int v[])   { return imp(v[0] && imp(v[0], v[1]), v[1]); }
int modusTollens(const int v[])  { return imp(!v[1] && imp(v[0], v[1]), !v[0]); }
int hypSyllogism(const int v[])  { return imp(imp(v[0], v[1]) && imp(v[1], v[2]), imp(v[0], v[2])); }
int disjSyllogism(const int v[]) { return imp((v[0] || v[1]) && !v[0], v[1]); }
int resolution(const int v[])    { return imp((v[0] || v[1]) && (!v[0] || v[2]), v[1] || v[2]); }
int fallacyAffirm(const int v[]) { return imp(v[1] && imp(v[0], v[1]), v[0]); }

const char *classify(Formula f, int n) {
    int trues = 0, rows = 1 << n, val[3];
    for (int m = 0; m < rows; m++) {
        for (int i = 0; i < n; i++) val[i] = (m >> i) & 1;
        trues += f(val) ? 1 : 0;
    }
    return trues == rows ? "tautology" : trues == 0 ? "contradiction" : "contingency";
}

int equivalent(Formula f, Formula g, int n) {
    int val[3];
    for (int m = 0; m < (1 << n); m++) {
        for (int i = 0; i < n; i++) val[i] = (m >> i) & 1;
        if (!f(val) != !g(val)) return 0;   /* f <-> g fails on this row */
    }
    return 1;
}

int main(void) {
    printf("p v ~p          : %s\n", classify(f_excludedMiddle, 1));
    printf("p ^ ~p          : %s\n", classify(f_contradiction, 1));
    printf("p -> q          : %s\n\n", classify(f_contingency, 2));

    printf("~(p^q) == ~p v ~q           ? %s\n", equivalent(f_dm1, f_dm2, 2) ? "yes" : "no");
    printf("p v (q^r) == (pvq)^(pvr)    ? %s\n", equivalent(f_d1, f_d2, 3) ? "yes" : "no");
    printf("p -> q == ~p v q            ? %s\n", equivalent(f_i1, f_i2, 2) ? "yes" : "no");
    printf("p -> q == q -> p            ? %s\n\n", equivalent(f_i1, f_c1, 2) ? "yes" : "no");

    printf("Rules of inference (valid iff tautology):\n");
    printf("  Modus ponens             : %s\n", classify(modusPonens, 2));
    printf("  Modus tollens            : %s\n", classify(modusTollens, 2));
    printf("  Hypothetical syllogism   : %s\n", classify(hypSyllogism, 3));
    printf("  Disjunctive syllogism    : %s\n", classify(disjSyllogism, 2));
    printf("  Resolution               : %s\n", classify(resolution, 3));
    printf("  Affirming the conclusion : %s  (a fallacy)\n", classify(fallacyAffirm, 2));
    return 0;
}
