/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1: Intermediate code for Boolean expressions with backpatching
 * One-pass translation of B -> B || M B | B && M B | ! B | ( B ) | id relop id
 * | true | false. Jumps are emitted with empty targets and kept in
 * truelist / falselist; backpatch(list, quad) fills them in later
 * (M records the index of the next instruction).
 * Build: gcc -Wall -std=c11 cd_backpatching.c -o backpatch
 * Run:   ./backpatch ["a < b || c < d && e < f"]
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define MAXQ 100
static char quad[MAXQ][48];
static int target[MAXQ];                 /* -1 = not yet filled */
static int nextquad = 100;               /* instructions are numbered from 100 */
#define Q(i) ((i) - 100)

typedef struct { int items[MAXQ]; int n; } List;
static List makelist(int i) { List l = { { i }, 1 }; return l; }
static List merge(List a, List b) { for (int i = 0; i < b.n; i++) a.items[a.n++] = b.items[i]; return a; }
static void backpatch(List l, int t) {
    printf("    backpatch {");
    for (int i = 0; i < l.n; i++) { target[Q(l.items[i])] = t; printf(i ? ",%d" : "%d", l.items[i]); }
    printf("} with %d\n", t);
}
static int emit(const char *s) { snprintf(quad[Q(nextquad)], 48, "%s", s); target[Q(nextquad)] = -1; return nextquad++; }

typedef struct { List t, f; } B;
static const char *ip;
static void skip(void) { while (isspace((unsigned char)*ip)) ip++; }

static B orexpr(void);
static B primary(void) {
    B b;
    skip();
    if (*ip == '!') { ip++; B x = primary(); b.t = x.f; b.f = x.t; return b; }   /* swap lists */
    if (*ip == '(') { ip++; b = orexpr(); skip(); ip++; return b; }
    if (!strncmp(ip, "true", 4))  { ip += 4; b.t = makelist(emit("goto")); b.f.n = 0; return b; }
    if (!strncmp(ip, "false", 5)) { ip += 5; b.f = makelist(emit("goto")); b.t.n = 0; return b; }
    char x[16], op[3], y[16]; int n;
    if (sscanf(ip, " %15[a-z0-9] %2[<>=!] %15[a-z0-9]%n", x, op, y, &n) != 3) { printf("syntax error at '%s'\n", ip); exit(1); }
    ip += n;
    char s[48];
    snprintf(s, sizeof s, "if %s %s %s goto", x, op, y);
    b.t = makelist(emit(s));             /* B.truelist = {nextquad}     */
    b.f = makelist(emit("goto"));        /* B.falselist = {nextquad + 1} */
    return b;
}
static B andexpr(void) {
    B b1 = primary();
    for (skip(); !strncmp(ip, "&&", 2); skip()) {
        ip += 2;
        int M = nextquad;                /* M.instr */
        B b2 = primary();
        printf("  B -> B1 && M B2  (M.instr = %d)\n", M);
        backpatch(b1.t, M);              /* if B1 true, evaluate B2 */
        b1.t = b2.t;
        b1.f = merge(b1.f, b2.f);
    }
    return b1;
}
static B orexpr(void) {
    B b1 = andexpr();
    for (skip(); !strncmp(ip, "||", 2); skip()) {
        ip += 2;
        int M = nextquad;
        B b2 = andexpr();
        printf("  B -> B1 || M B2  (M.instr = %d)\n", M);
        backpatch(b1.f, M);              /* if B1 false, evaluate B2 */
        b1.t = merge(b1.t, b2.t);
        b1.f = b2.f;
    }
    return b1;
}

static void print_list(const char *name, List l) {
    printf("%s = {", name);
    for (int i = 0; i < l.n; i++) printf(i ? ",%d" : "%d", l.items[i]);
    printf("}\n");
}

int main(int argc, char **argv) {
    ip = argc > 1 ? argv[1] : "a < b || c < d && e < f";
    printf("Boolean expression: %s\n\nReductions:\n", ip);
    B b = orexpr();
    printf("\n");
    print_list("B.truelist ", b.t);
    print_list("B.falselist", b.f);
    printf("\nCode (unfilled targets shown as _ , to be patched by the enclosing statement):\n");
    for (int i = 100; i < nextquad; i++) {
        if (target[Q(i)] >= 0) printf("  %d: %s %d\n", i, quad[Q(i)], target[Q(i)]);
        else printf("  %d: %s _\n", i, quad[Q(i)]);
    }
    printf("\nE.g. in  if (B) S1 else S2  the truelist is patched to S1 and the falselist to S2.\n");
    return 0;
}
