/* Course: CSC376 Compiler Design and Construction
 * Unit 2.1: Optimization of DFA-based pattern matchers - regex directly to DFA
 * Builds the syntax tree of the augmented regex (r)#, computes nullable,
 * firstpos, lastpos and followpos for every node, and constructs the DFA
 * whose states are sets of positions (no NFA needed). Sets are bitmasks.
 * Build: gcc -Wall -std=c11 cd_regex_to_dfa_direct.c -o re2dfa
 * Run:   ./re2dfa ["regex"]   (default (a|b)*abb; operators | * and implicit concatenation)
 */
#include <stdio.h>
#include <string.h>

#define MAXN 64
typedef unsigned long Set;               /* bit i = position i */

typedef struct { char op; int left, right, pos; int nullable; Set first, last; } Node;
static Node t[MAXN];
static int nn = 0, npos = 0;
static char symbol_at[32];               /* symbol at each position */
static Set follow[32];

static int leaf(char c) {
    t[nn] = (Node){ c, -1, -1, ++npos, 0, 0, 0 };
    symbol_at[npos] = c;
    t[nn].first = t[nn].last = 1UL << npos;
    return nn++;
}
static int node(char op, int l, int r) { t[nn] = (Node){ op, l, r, 0, 0, 0, 0 }; return nn++; }

/* recursive-descent parser for: alt -> cat ('|' cat)*, cat -> star+, star -> atom '*'* */
static const char *re;
static int alt(void);
static int atom(void) {
    if (*re == '(') { re++; int n = alt(); re++; return n; }
    return leaf(*re++);
}
static int star(void) { int n = atom(); while (*re == '*') { re++; n = node('*', n, -1); } return n; }
static int cat(void) {
    int n = star();
    while (*re && *re != '|' && *re != ')') n = node('.', n, star());
    return n;
}
static int alt(void) { int n = cat(); while (*re == '|') { re++; n = node('|', n, cat()); } return n; }

static void compute(int i) {            /* post-order: nullable, firstpos, lastpos, followpos */
    Node *n = &t[i];
    if (n->op == '.' || n->op == '|' || n->op == '*') {
        compute(n->left);
        if (n->right >= 0) compute(n->right);
    }
    Node *l = n->left >= 0 ? &t[n->left] : NULL, *r = n->right >= 0 ? &t[n->right] : NULL;
    switch (n->op) {
    case '|': n->nullable = l->nullable || r->nullable;
              n->first = l->first | r->first; n->last = l->last | r->last; break;
    case '.': n->nullable = l->nullable && r->nullable;
              n->first = l->nullable ? l->first | r->first : l->first;
              n->last  = r->nullable ? l->last | r->last : r->last;
              for (int p = 1; p <= npos; p++) if (l->last >> p & 1) follow[p] |= r->first;
              break;
    case '*': n->nullable = 1; n->first = l->first; n->last = l->last;
              for (int p = 1; p <= npos; p++) if (n->last >> p & 1) follow[p] |= n->first;
              break;
    default:  break;                    /* leaf: set in leaf() */
    }
}
static void print_set(Set s) {
    printf("{");
    int first = 1;
    for (int p = 1; p <= npos; p++) if (s >> p & 1) { printf(first ? "%d" : ",%d", p); first = 0; }
    printf("}");
}

int main(int argc, char **argv) {
    char buf[100];
    snprintf(buf, sizeof buf, "(%s)#", argc > 1 ? argv[1] : "(a|b)*abb");
    re = buf;
    int root = alt();
    compute(root);

    printf("Augmented regex: %s\n\nPositions and followpos:\n", buf);
    for (int p = 1; p <= npos; p++) { printf("  %2d  %c  followpos = ", p, symbol_at[p]); print_set(follow[p]); printf("\n"); }
    printf("firstpos(root) = "); print_set(t[root].first); printf("\n\n");

    char alphabet[16]; int na = 0;
    for (int p = 1; p <= npos; p++)
        if (symbol_at[p] != '#' && !memchr(alphabet, symbol_at[p], na)) alphabet[na++] = symbol_at[p];

    Set states[64]; int ns = 0, trans[64][16];
    states[ns++] = t[root].first;
    for (int s = 0; s < ns; s++) {
        for (int a = 0; a < na; a++) {
            Set u = 0;                   /* union of followpos(p) for p in S with symbol a */
            for (int p = 1; p <= npos; p++) if ((states[s] >> p & 1) && symbol_at[p] == alphabet[a]) u |= follow[p];
            int k;
            for (k = 0; k < ns && states[k] != u; k++) ;
            if (k == ns && u) states[ns++] = u;
            trans[s][a] = u ? k : -1;
        }
    }
    int endpos = npos;                   /* position of # */
    printf("DFA (* = accepting: contains the position of #)\n  state  positions        ");
    for (int a = 0; a < na; a++) printf("  %c ", alphabet[a]);
    printf("\n");
    for (int s = 0; s < ns; s++) {
        printf("  %c%c  ", (states[s] >> endpos & 1) ? '*' : ' ', 'A' + s);
        char tmp[64]; int len = 0;
        len += sprintf(tmp + len, "{");
        for (int p = 1, f = 1; p <= npos; p++) if (states[s] >> p & 1) { len += sprintf(tmp + len, f ? "%d" : ",%d", p); f = 0; }
        sprintf(tmp + len, "}");
        printf("  %-16s", tmp);
        for (int a = 0; a < na; a++) printf("  %c ", trans[s][a] >= 0 ? 'A' + trans[s][a] : '-');
        printf("\n");
    }
    return 0;
}
