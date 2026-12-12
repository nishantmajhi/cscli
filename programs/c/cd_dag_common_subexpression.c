/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1 and 4.3: DAG representation of a basic block and common subexpression elimination
 * Builds the DAG for a basic block of three-address statements using the
 * value-number method: before creating node (op, l, r) look it up; if it
 * exists, reuse it (a common subexpression). Each node keeps a list of
 * attached variable names. Optimized code is regenerated from the DAG.
 * Build: gcc -Wall -std=c11 cd_dag_common_subexpression.c -o dag
 * Run:   ./dag
 */
#include <stdio.h>
#include <string.h>

typedef struct {
    char op[4];              /* "" for a leaf */
    char leaf[8];            /* initial name or constant for leaves */
    int left, right;         /* child node numbers, -1 if none */
    char names[8][8];        /* variables currently holding this value */
    int nnames;
} Node;

static Node dag[100];
static int nn = 0;
static char varname[50][8];
static int varnode[50], nvars = 0;          /* current node for each variable */

static int current(const char *v) {         /* node for v, creating a leaf v0 if needed */
    for (int i = 0; i < nvars; i++) if (!strcmp(varname[i], v)) return varnode[i];
    for (int i = 0; i < nn; i++) if (!dag[i].op[0] && !strcmp(dag[i].leaf, v)) return i;
    Node *n = &dag[nn];
    memset(n, 0, sizeof *n);
    strcpy(n->leaf, v); n->left = n->right = -1;
    return nn++;
}
static void attach(const char *v, int node) {
    for (int i = 0; i < nn; i++)             /* remove v from the node it was attached to */
        for (int k = 0; k < dag[i].nnames; k++)
            if (!strcmp(dag[i].names[k], v)) { dag[i].names[k][0] = 0; }
    strcpy(dag[node].names[dag[node].nnames++], v);
    for (int i = 0; i < nvars; i++) if (!strcmp(varname[i], v)) { varnode[i] = node; return; }
    strcpy(varname[nvars], v); varnode[nvars++] = node;
}
static int find_or_make(const char *op, int l, int r) {
    for (int i = 0; i < nn; i++)
        if (!strcmp(dag[i].op, op) && ((dag[i].left == l && dag[i].right == r) ||
            /* + and * are commutative */
            ((op[0] == '+' || op[0] == '*') && dag[i].left == r && dag[i].right == l))) {
            printf("      (common subexpression: reusing node n%d)\n", i);
            return i;
        }
    Node *n = &dag[nn];
    memset(n, 0, sizeof *n);
    strcpy(n->op, op); n->left = l; n->right = r;
    return nn++;
}
static const char *label(int i) {          /* a name to use for node i */
    static char buf[4][16]; static int k;
    k = (k + 1) % 4;
    for (int j = 0; j < dag[i].nnames; j++) if (dag[i].names[j][0]) return dag[i].names[j];
    if (!dag[i].op[0]) { snprintf(buf[k], 16, "%s", dag[i].leaf); return buf[k]; }
    snprintf(buf[k], 16, "n%d", i);
    return buf[k];
}

int main(void) {
    /* block: x = op y z  written as "x y op z" (op may be '=' for copy) */
    const char *block[][4] = {
        { "a", "b", "+", "c" },
        { "b", "a", "-", "d" },
        { "c", "b", "+", "c" },
        { "d", "a", "-", "d" },        /* same as b = a - d : common subexpression */
        { "e", "b", "+", "c" },        /* same value as c */
    };
    int n = sizeof block / sizeof block[0];
    printf("Basic block:\n");
    for (int i = 0; i < n; i++) printf("  %s = %s %s %s\n", block[i][0], block[i][1], block[i][2], block[i][3]);
    printf("\nBuilding the DAG:\n");
    for (int i = 0; i < n; i++) {
        printf("  %s = %s %s %s\n", block[i][0], block[i][1], block[i][2], block[i][3]);
        int l = current(block[i][1]), r = current(block[i][3]);
        attach(block[i][0], find_or_make(block[i][2], l, r));
    }
    printf("\nDAG nodes:\n");
    for (int i = 0; i < nn; i++) {
        if (!dag[i].op[0]) printf("  n%-2d leaf %s0", i, dag[i].leaf);
        else printf("  n%-2d %s  (n%d, n%d)", i, dag[i].op, dag[i].left, dag[i].right);
        printf("   attached:");
        for (int k = 0; k < dag[i].nnames; k++) if (dag[i].names[k][0]) printf(" %s", dag[i].names[k]);
        printf("\n");
    }
    printf("\nCode regenerated from the DAG (each interior node computed once):\n");
    for (int i = 0; i < nn; i++) {
        if (!dag[i].op[0]) continue;
        const char *target = label(i);
        printf("  %s = %s %s %s\n", target, label(dag[i].left), dag[i].op, label(dag[i].right));
        for (int k = 0; k < dag[i].nnames; k++)        /* other live names get a copy */
            if (dag[i].names[k][0] && strcmp(dag[i].names[k], target)) printf("  %s = %s\n", dag[i].names[k], target);
    }
    return 0;
}
