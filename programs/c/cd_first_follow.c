/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Top-down parsing - computing FIRST and FOLLOW sets
 * Iterates the FIRST and FOLLOW rules until no set changes. Nonterminals
 * are single uppercase letters, terminals other characters, '#' is epsilon,
 * '$' is end of input. Grammar: E -> TR, R -> +TR | #, T -> FY,
 * Y -> *FY | #, F -> (E) | i   (R stands for E', Y for T', i for id).
 * Build: gcc -Wall -std=c11 cd_first_follow.c -o firstfollow
 * Run:   ./firstfollow
 */
#include <stdio.h>
#include <string.h>

static const char *prods[] = { "E=TR", "R=+TR", "R=#", "T=FY", "Y=*FY", "Y=#", "F=(E)", "F=i" };
static const int np = sizeof prods / sizeof prods[0];
static char first[26][32], follow[26][32];

static int isnt(char c) { return c >= 'A' && c <= 'Z'; }
static int add(char *set, char c) {             /* returns 1 if c was new */
    if (strchr(set, c)) return 0;
    size_t n = strlen(set); set[n] = c; set[n + 1] = '\0';
    return 1;
}

/* FIRST of the string s; adds to out; returns 1 if s can derive epsilon */
static int first_of_string(const char *s, char *out, int *changed) {
    for (; *s; s++) {
        if (*s == '#') continue;
        if (!isnt(*s)) { *changed |= add(out, *s); return 0; }
        for (const char *p = first[*s - 'A']; *p; p++) if (*p != '#') *changed |= add(out, *p);
        if (!strchr(first[*s - 'A'], '#')) return 0;
    }
    return 1;
}

int main(void) {
    int changed = 1;
    while (changed) {                            /* FIRST */
        changed = 0;
        for (int i = 0; i < np; i++) {
            char A = prods[i][0];
            if (first_of_string(prods[i] + 2, first[A - 'A'], &changed)) changed |= add(first[A - 'A'], '#');
        }
    }
    add(follow[prods[0][0] - 'A'], '$');         /* $ in FOLLOW(start) */
    changed = 1;
    while (changed) {                            /* FOLLOW */
        changed = 0;
        for (int i = 0; i < np; i++) {
            char A = prods[i][0];
            const char *body = prods[i] + 2;
            for (const char *b = body; *b; b++) {
                if (!isnt(*b)) continue;
                /* A -> alpha B beta: FIRST(beta) - {#} in FOLLOW(B);
                   if beta =>* #, FOLLOW(A) in FOLLOW(B) */
                int dummy = 0;
                char tmp[32] = "";
                int nullable = first_of_string(b + 1, tmp, &dummy);
                for (char *p = tmp; *p; p++) changed |= add(follow[*b - 'A'], *p);
                if (nullable) for (char *p = follow[A - 'A']; *p; p++) changed |= add(follow[*b - 'A'], *p);
            }
        }
    }
    printf("Grammar (# = epsilon):\n");
    for (int i = 0; i < np; i++) printf("  %c -> %s\n", prods[i][0], prods[i] + 2);
    printf("\n%-4s %-16s %s\n", "NT", "FIRST", "FOLLOW");
    const char order[] = "ERTYF";
    for (const char *c = order; *c; c++) {
        char f1[64] = "{", f2[64] = "{";
        for (char *p = first[*c - 'A']; *p; p++) { size_t n = strlen(f1); f1[n] = *p; f1[n + 1] = p[1] ? ',' : '\0'; f1[n + 2] = '\0'; }
        for (char *p = follow[*c - 'A']; *p; p++) { size_t n = strlen(f2); f2[n] = *p; f2[n + 1] = p[1] ? ',' : '\0'; f2[n + 2] = '\0'; }
        strcat(f1, "}"); strcat(f2, "}");
        printf("%-4c %-16s %s\n", *c, f1, f2);
    }
    return 0;
}
