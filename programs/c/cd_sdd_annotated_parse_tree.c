/* Course: CSC376 Compiler Design and Construction
 * Unit 2.3: Syntax Directed Definitions - synthesized and inherited attributes
 * Part 1 (S-attributed): builds the parse tree of an expression for
 *   L -> E n, E -> E + T | T, T -> T * F | F, F -> ( E ) | digit
 * and prints the ANNOTATED parse tree with the synthesized attribute val.
 * Part 2 (L-attributed): for the declaration D -> T L, L -> L , id | id the
 * inherited attribute L.inh = T.type is passed down to every id.
 * Build: gcc -Wall -std=c11 cd_sdd_annotated_parse_tree.c -o sdd
 * Run:   ./sdd ["3*5+4"]
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

typedef struct Node { char sym[8]; int val; struct Node *kid[3]; int nkids; } Node;
static const char *ip;

static Node *mk(const char *s) { Node *n = calloc(1, sizeof *n); snprintf(n->sym, sizeof n->sym, "%s", s); return n; }
static Node *add(Node *p, Node *c) { p->kid[p->nkids++] = c; return p; }

/* Left recursion is handled by loops, but the tree is built with the
   original left-recursive shape so it looks like the textbook tree. */
static Node *E(void);
static Node *F(void) {
    Node *f = mk("F");
    if (*ip == '(') { ip++; add(f, mk("(")); Node *e = E(); add(f, e); ip++; add(f, mk(")")); f->val = e->val; }
    else { Node *d = mk("digit"); d->val = *ip++ - '0'; add(f, d); f->val = d->val; }   /* F.val = digit.lexval */
    return f;
}
static Node *T(void) {
    Node *t = add(mk("T"), F());
    t->val = t->kid[0]->val;                                    /* T.val = F.val */
    while (*ip == '*') {
        ip++;
        Node *nt = mk("T");
        add(nt, t); add(nt, mk("*")); Node *f = add(nt, F())->kid[2];
        nt->val = t->val * f->val;                              /* T.val = T1.val * F.val */
        t = nt;
    }
    return t;
}
static Node *E(void) {
    Node *e = add(mk("E"), T());
    e->val = e->kid[0]->val;                                    /* E.val = T.val */
    while (*ip == '+') {
        ip++;
        Node *ne = mk("E");
        add(ne, e); add(ne, mk("+")); Node *t = add(ne, T())->kid[2];
        ne->val = e->val + t->val;                              /* E.val = E1.val + T.val */
        e = ne;
    }
    return e;
}
static void print(Node *n, int depth) {
    printf("%*s%s", depth * 3, "", n->sym);
    if (!strcmp(n->sym, "digit")) printf(".lexval = %d", n->val);
    else if (isupper((unsigned char)n->sym[0])) printf(".val = %d", n->val);
    printf("\n");
    for (int i = 0; i < n->nkids; i++) print(n->kid[i], depth + 1);
}

/* Part 2: L-attributed definition with an inherited attribute */
static void L(char **ids, int n, const char *inh, int depth) {
    printf("%*sL.inh = %s\n", depth * 3, "", inh);
    if (n > 1) {                                                /* L -> L1 , id : L1.inh = L.inh */
        L(ids, n - 1, inh, depth + 1);
        printf("%*s,\n", (depth + 1) * 3, "");
    }
    printf("%*sid (%s)   addType(%s, %s)\n", (depth + 1) * 3, "", ids[n - 1], ids[n - 1], inh);
}

int main(int argc, char **argv) {
    const char *input = argc > 1 ? argv[1] : "3*5+4";
    for (const char *p = input; *p; p++)
        if (!strchr("0123456789+*()", *p)) { printf("only digits, + * ( ) allowed\n"); return 1; }
    ip = input;
    Node *L1 = mk("L");
    Node *e = E();
    add(L1, e); add(L1, mk("n"));
    L1->val = e->val;
    printf("Part 1: annotated parse tree for %s (S-attributed SDD)\n", input);
    print(L1, 0);
    printf("Result printed by L -> E n : %d\n\n", L1->val);

    char *ids[] = { "id1", "id2", "id3" };
    printf("Part 2: declaration  float id1, id2, id3  (L-attributed SDD)\n");
    printf("D\n   T.type = float\n");
    L(ids, 3, "float", 1);
    return 0;
}
