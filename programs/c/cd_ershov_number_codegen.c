/* Course: CSC376 Compiler Design and Construction
 * Unit 4.2: Optimal code generation for expression trees (Ershov numbers)
 * Labels each node of an expression tree with the minimum number of
 * registers needed to evaluate it without stores (leaf = 1; interior node =
 * max(l, r) if different, else l + 1), then generates code evaluating the
 * child with the larger label first. When labels exceed the available
 * registers, the result of the bigger subtree is stored in a temporary.
 * (This is the base case of the dynamic-programming code-generation algorithm.)
 * Build: gcc -Wall -std=c11 cd_ershov_number_codegen.c -o ershov
 * Run:   ./ershov [registers]     (default 3; try 2 to see spills)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct Node { char name[4]; char op; struct Node *l, *r; int label; } Node;

static Node *leaf(const char *n) { Node *x = calloc(1, sizeof *x); snprintf(x->name, 4, "%s", n); return x; }
static Node *op(char o, Node *l, Node *r) { Node *x = calloc(1, sizeof *x); x->op = o; x->l = l; x->r = r; return x; }

static int label(Node *n) {
    if (!n->op) return n->label = 1;
    int a = label(n->l), b = label(n->r);
    return n->label = a == b ? a + 1 : (a > b ? a : b);
}
static void show(Node *n) { if (!n->op) printf("%s", n->name); else { printf("("); show(n->l); printf(" %c ", n->op); show(n->r); printf(")"); } }
static void show_labels(Node *n, int depth) {
    if (!n) return;
    show_labels(n->r, depth + 1);
    printf("%*s%s [%d]\n", depth * 5, "", n->op ? (char[2]){ n->op, 0 } : n->name, n->label);
    show_labels(n->l, depth + 1);
}
static const char *mnem(char o) { return o == '+' ? "ADD" : o == '-' ? "SUB" : o == '*' ? "MUL" : "DIV"; }

static int R, ntemps = 0, ninstr = 0;
/* gen(n, b): evaluate n using registers R(b) .. R(R-1); returns the result register.
   If label(n) fits in the available registers no store is needed and the
   result ends up in R(b + label - 1). */
static int gen(Node *n, int b) {
    if (!n->op) { printf("    LD  R%d, %s\n", b, n->name); ninstr++; return b; }
    int avail = R - b, k = n->label;
    Node *big = n->l->label >= n->r->label ? n->l : n->r, *small = big == n->l ? n->r : n->l;
    int rb, rs, dst;
    if (k <= avail) {
        if (big->label == small->label) rb = gen(big, b + 1);   /* equal labels: big into higher regs */
        else rb = gen(big, b);                                  /* big uses b..b+k-1 */
        rs = gen(small, b);                                     /* small fits below rb */
        dst = rb;
    } else {
        /* not enough registers: evaluate the big subtree, store it in memory,
           evaluate the small subtree, then reload the big result */
        rb = gen(big, b);
        char t[8];
        snprintf(t, sizeof t, "T%d", ++ntemps);
        printf("    ST  %s, R%d          ; spill\n", t, rb); ninstr++;
        rs = gen(small, b);
        rb = rs == b ? b + 1 : b;
        printf("    LD  R%d, %s\n", rb, t); ninstr++;
        dst = rs;
    }
    int rl = big == n->l ? rb : rs, rr = big == n->l ? rs : rb;
    printf("    %s R%d, R%d, R%d\n", mnem(n->op), dst, rl, rr); ninstr++;
    return dst;
}

int main(int argc, char **argv) {
    R = argc > 1 ? atoi(argv[1]) : 3;
    if (R < 2) R = 2;
    /* (a - b) + e * (c + d)   -- dragon book Fig. 8.23 */
    Node *t = op('+', op('-', leaf("a"), leaf("b")), op('*', leaf("e"), op('+', leaf("c"), leaf("d"))));
    printf("Expression: "); show(t); printf("\n\n");
    label(t);
    printf("Tree with Ershov numbers (rotated, root at left):\n");
    show_labels(t, 0);
    printf("\nThe whole tree needs %d registers; generating code with %d:\n", t->label, R);
    int r = gen(t, 0);
    printf("\nResult in R%d, %d instructions, %d spill(s).\n", r, ninstr, ntemps);
    return 0;
}
