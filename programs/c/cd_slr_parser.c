/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: LR parsing - LR(0) items, canonical collection and SLR(1) parser
 * For the augmented expression grammar S -> E, E -> E+T | T, T -> T*F | F,
 * F -> (E) | i the program computes CLOSURE and GOTO, prints the canonical
 * collection of LR(0) item sets, builds the SLR ACTION/GOTO table (reduce
 * on FOLLOW(A)), and parses an input string showing the stack of states.
 * Build: gcc -Wall -std=c11 cd_slr_parser.c -o slr
 * Run:   ./slr ["i*(i+i)"]
 */
#include <stdio.h>
#include <string.h>

static const char *prods[] = { "S=E", "E=E+T", "E=T", "T=T*F", "T=F", "F=(E)", "F=i" };
#define NP 7
#define MAXS 30
#define MAXI 30
static const char *TERMS = "i+*()$", *NTS = "ETF";

typedef struct { int p, dot; } Item;
typedef struct { Item it[MAXI]; int n; } State;
static State C[MAXS];
static int ns = 0;
static int go[MAXS][128];                      /* GOTO on any symbol, -1 = none */

static int isnt(char c) { return c >= 'A' && c <= 'Z'; }
static const char *body(int p) { return prods[p] + 2; }
static int has(State *s, int p, int d) { for (int i = 0; i < s->n; i++) if (s->it[i].p == p && s->it[i].dot == d) return 1; return 0; }

static void closure(State *s) {
    for (int i = 0; i < s->n; i++) {           /* s->n grows while we scan */
        char X = body(s->it[i].p)[s->it[i].dot];
        if (!isnt(X)) continue;
        for (int p = 0; p < NP; p++)
            if (prods[p][0] == X && !has(s, p, 0)) s->it[s->n++] = (Item){ p, 0 };
    }
}
static int same(State *a, State *b) {
    if (a->n != b->n) return 0;
    for (int i = 0; i < a->n; i++) if (!has(b, a->it[i].p, a->it[i].dot)) return 0;
    return 1;
}
static void print_item(Item it) {
    const char *b = body(it.p);
    printf("%c -> %.*s.%s", prods[it.p][0], it.dot, b, b + it.dot);
}

static char follow[26][16];
static int add(char *s, char c) { if (strchr(s, c)) return 0; size_t n = strlen(s); s[n] = c; s[n + 1] = 0; return 1; }
static void compute_follow(void) {
    /* this grammar has no epsilon rules, so FIRST(X) is easy to obtain */
    char first[26][16] = { { 0 } };
    for (int ch = 1; ch;) { ch = 0;
        for (int p = 0; p < NP; p++) { char X = body(p)[0];
            if (!isnt(X)) ch |= add(first[prods[p][0] - 'A'], X);
            else for (char *q = first[X - 'A']; *q; q++) ch |= add(first[prods[p][0] - 'A'], *q); } }
    add(follow['S' - 'A'], '$');
    for (int ch = 1; ch;) { ch = 0;
        for (int p = 0; p < NP; p++) for (const char *b = body(p); *b; b++) {
            if (!isnt(*b)) continue;
            char nx = b[1];
            if (!nx) for (char *q = follow[prods[p][0] - 'A']; *q; q++) ch |= add(follow[*b - 'A'], *q);
            else if (!isnt(nx)) ch |= add(follow[*b - 'A'], nx);
            else for (char *q = first[nx - 'A']; *q; q++) ch |= add(follow[*b - 'A'], *q);
        } }
}

int main(int argc, char **argv) {
    memset(go, -1, sizeof go);
    C[0].it[0] = (Item){ 0, 0 }; C[0].n = 1;
    closure(&C[0]); ns = 1;
    const char *symbols = "E T F i + * ( )";
    for (int s = 0; s < ns; s++) {
        for (const char *X = symbols; *X; X++) {
            if (*X == ' ') continue;
            State t = { .n = 0 };
            for (int i = 0; i < C[s].n; i++)
                if (body(C[s].it[i].p)[C[s].it[i].dot] == *X) t.it[t.n++] = (Item){ C[s].it[i].p, C[s].it[i].dot + 1 };
            if (!t.n) continue;
            closure(&t);
            int k;
            for (k = 0; k < ns && !same(&C[k], &t); k++) ;
            if (k == ns) C[ns++] = t;
            go[s][(int)*X] = k;
        }
    }
    printf("Canonical collection of LR(0) items:\n");
    for (int s = 0; s < ns; s++) {
        printf("I%d:\n", s);
        for (int i = 0; i < C[s].n; i++) { printf("    "); print_item(C[s].it[i]); printf("\n"); }
    }

    compute_follow();
    /* SLR table: ACTION as strings "s5", "r3", "acc" */
    char action[MAXS][128][8];
    memset(action, 0, sizeof action);
    int conflicts = 0;
    for (int s = 0; s < ns; s++)
        for (int i = 0; i < C[s].n; i++) {
            Item it = C[s].it[i];
            char a = body(it.p)[it.dot];
            char cell[8];
            if (a && !isnt(a)) {
                snprintf(cell, sizeof cell, "s%d", go[s][(int)a]);
                if (action[s][(int)a][0] && strcmp(action[s][(int)a], cell)) conflicts++;
                strcpy(action[s][(int)a], cell);
            } else if (!a) {
                if (it.p == 0) { strcpy(action[s]['$'], "acc"); continue; }
                for (char *f = follow[prods[it.p][0] - 'A']; *f; f++) {
                    snprintf(cell, sizeof cell, "r%d", it.p);
                    if (action[s][(int)*f][0] && strcmp(action[s][(int)*f], cell)) conflicts++;
                    strcpy(action[s][(int)*f], cell);
                }
            }
        }
    printf("\nSLR parsing table (%s; rN = reduce by production N):\n", conflicts ? "CONFLICTS - not SLR(1)" : "no conflicts");
    for (int p = 1; p < NP; p++) printf("  (%d) %c -> %s\n", p, prods[p][0], body(p));
    printf("\nstate |");
    for (const char *t = TERMS; *t; t++) printf(" %-4c", *t);
    printf("|");
    for (const char *A = NTS; *A; A++) printf(" %-3c", *A);
    printf("\n");
    for (int s = 0; s < ns; s++) {
        printf("%5d |", s);
        for (const char *t = TERMS; *t; t++) printf(" %-4s", action[s][(int)*t]);
        printf("|");
        for (const char *A = NTS; *A; A++) { if (go[s][(int)*A] >= 0) printf(" %-3d", go[s][(int)*A]); else printf("    "); }
        printf("\n");
    }

    /* LR parsing algorithm */
    char input[100];
    snprintf(input, sizeof input, "%s$", argc > 1 ? argv[1] : "i*(i+i)");
    int st[100], top = 0; char sym[100]; st[0] = 0;
    const char *ip = input;
    printf("\n%-28s %-12s %s\n", "STACK", "INPUT", "ACTION");
    for (;;) {
        char buf[200] = "", tmp[16];
        for (int i = 0; i <= top; i++) { if (i) { sprintf(tmp, "%c", sym[i]); strcat(buf, tmp); } sprintf(tmp, "%d", st[i]); strcat(buf, tmp); }
        printf("%-28s %-12s ", buf, ip);
        const char *act = strchr(TERMS, *ip) ? action[st[top]][(int)*ip] : "";
        if (act[0] == 's') { int k; sscanf(act + 1, "%d", &k); sym[++top] = *ip++; st[top] = k; printf("shift %d\n", k); }
        else if (act[0] == 'r') {
            int p; sscanf(act + 1, "%d", &p);
            top -= (int)strlen(body(p));
            char A = prods[p][0];
            int k = go[st[top]][(int)A];
            sym[++top] = A; st[top] = k;
            printf("reduce %c -> %s, goto %d\n", A, body(p), k);
        } else if (!strcmp(act, "acc")) { printf("ACCEPT\n"); return 0; }
        else { printf("ERROR\n"); return 1; }
    }
}
