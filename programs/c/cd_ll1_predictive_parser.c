/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Top-down parsing - LL(1) parse table and non-recursive predictive parser
 * Computes FIRST and FOLLOW, fills the table M[A, a] (reporting conflicts if
 * the grammar is not LL(1)), then parses input with an explicit stack,
 * printing stack, input and action at every step.
 * Grammar (R = E', Y = T', i = id, # = epsilon):
 *   E -> TR   R -> +TR | #   T -> FY   Y -> *FY | #   F -> (E) | i
 * Build: gcc -Wall -std=c11 cd_ll1_predictive_parser.c -o ll1
 * Run:   ./ll1 ["i+i*i"]
 */
#include <stdio.h>
#include <string.h>

static const char *prods[] = { "E=TR", "R=+TR", "R=#", "T=FY", "Y=*FY", "Y=#", "F=(E)", "F=i" };
#define NP ((int)(sizeof prods / sizeof prods[0]))
static const char *NT = "ERTYF", *TERMS = "i+*()$";
static char first[26][16], follow[26][16];
static int table[26][128];                       /* production index + 1, 0 = error */

static int isnt(char c) { return c >= 'A' && c <= 'Z'; }
static int add(char *s, char c) { if (strchr(s, c)) return 0; size_t n = strlen(s); s[n] = c; s[n + 1] = 0; return 1; }
static int first_str(const char *s, char *out, int *ch) {      /* returns 1 if s =>* # */
    for (; *s; s++) {
        if (*s == '#') continue;
        if (!isnt(*s)) { *ch |= add(out, *s); return 0; }
        for (char *p = first[*s - 'A']; *p; p++) if (*p != '#') *ch |= add(out, *p);
        if (!strchr(first[*s - 'A'], '#')) return 0;
    }
    return 1;
}

int main(int argc, char **argv) {
    int ch = 1, d;
    while (ch) { ch = 0; for (int i = 0; i < NP; i++) if (first_str(prods[i] + 2, first[prods[i][0] - 'A'], &ch)) ch |= add(first[prods[i][0] - 'A'], '#'); }
    add(follow['E' - 'A'], '$');
    ch = 1;
    while (ch) {
        ch = 0;
        for (int i = 0; i < NP; i++)
            for (const char *b = prods[i] + 2; *b; b++) {
                if (!isnt(*b)) continue;
                char tmp[16] = "";
                if (first_str(b + 1, tmp, &d)) for (char *p = follow[prods[i][0] - 'A']; *p; p++) ch |= add(follow[*b - 'A'], *p);
                for (char *p = tmp; *p; p++) ch |= add(follow[*b - 'A'], *p);
            }
    }
    /* table: for A -> alpha, add it under every a in FIRST(alpha);
       if alpha =>* #, also under every b in FOLLOW(A) */
    int conflicts = 0;
    for (int i = 0; i < NP; i++) {
        char A = prods[i][0], f[16] = "";
        int nullable = first_str(prods[i] + 2, f, &d);
        if (nullable) strcat(f, follow[A - 'A']);
        for (char *p = f; *p; p++) {
            if (table[A - 'A'][(int)*p] && table[A - 'A'][(int)*p] != i + 1) { conflicts++; printf("Conflict at M[%c,%c]\n", A, *p); }
            table[A - 'A'][(int)*p] = i + 1;
        }
    }
    printf("LL(1) parse table (%s):\n     ", conflicts ? "NOT LL(1)" : "grammar is LL(1)");
    for (const char *t = TERMS; *t; t++) printf("%-9c", *t);
    printf("\n");
    for (const char *A = NT; *A; A++) {
        printf("  %c  ", *A);
        for (const char *t = TERMS; *t; t++) {
            int p = table[*A - 'A'][(int)*t];
            char cell[16] = "";
            if (p) snprintf(cell, sizeof cell, "%c->%s", *A, prods[p - 1] + 2);
            printf("%-9s", cell);
        }
        printf("\n");
    }

    char input[128];
    snprintf(input, sizeof input, "%s$", argc > 1 ? argv[1] : "i+i*i");
    char stack[128] = "$E";                      /* top is the last character */
    const char *ip = input;
    printf("\n%-14s %-14s %s\n", "STACK", "INPUT", "ACTION");
    for (;;) {
        size_t top = strlen(stack) - 1;
        char X = stack[top], a = *ip;
        printf("%-14s %-14s ", stack, ip);
        if (X == '$' && a == '$') { printf("ACCEPT\n"); return 0; }
        if (!isnt(X)) {
            if (X == a) { stack[top] = 0; ip++; printf("match %c\n", a); continue; }
            printf("ERROR: expected %c\n", X); return 1;
        }
        int p = table[X - 'A'][(int)a];
        if (!p) { printf("ERROR: M[%c,%c] is empty\n", X, a); return 1; }
        const char *body = prods[p - 1] + 2;
        printf("output %c -> %s\n", X, body);
        stack[top] = 0;
        if (strcmp(body, "#") != 0)                  /* push body reversed */
            for (int k = (int)strlen(body) - 1; k >= 0; k--) { size_t n = strlen(stack); stack[n] = body[k]; stack[n + 1] = 0; }
    }
}
