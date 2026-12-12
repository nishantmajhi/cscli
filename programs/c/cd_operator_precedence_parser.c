/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Bottom-up parsing - operator precedence parsing
 * Uses the operator precedence relations <., =., .> between terminals
 * (i = id, +, *, (, ), $) to find handles: shift while top <. or =. input,
 * reduce when top .> input (pop until a <. relation). Also derives
 * precedence functions f and g from the relation table.
 * Build: gcc -Wall -std=c11 cd_operator_precedence_parser.c -o opp
 * Run:   ./opp ["i+i*i"]
 */
#include <stdio.h>
#include <string.h>

static const char *T = "+*()i$";
/* rel[a][b]: relation between stack terminal a (row) and input b (column) */
static const char *rel[] = {
    /*        +    *    (    )    i    $  */
    /* + */ ">" "<" "<" ">" "<" ">",
    /* * */ ">" ">" "<" ">" "<" ">",
    /* ( */ "<" "<" "<" "=" "<" " ",
    /* ) */ ">" ">" " " ">" " " ">",
    /* i */ ">" ">" " " ">" " " ">",
    /* $ */ "<" "<" "<" " " "<" " ",
};
static int idx(char c) { const char *p = strchr(T, c); return p ? (int)(p - T) : -1; }
static char relation(char a, char b) { return rel[idx(a)][idx(b)]; }

int main(int argc, char **argv) {
    printf("Precedence relation table:\n    ");
    for (const char *b = T; *b; b++) printf(" %-2c ", *b);
    printf("\n");
    for (const char *a = T; *a; a++) {
        printf("  %c ", *a);
        for (const char *b = T; *b; b++) { char r = relation(*a, *b); printf(" %-2s ", r == '<' ? "<." : r == '>' ? ".>" : r == '=' ? "=." : " "); }
        printf("\n");
    }

    /* precedence functions: iterate f(a) > g(b) for .>, f(a) < g(b) for <. , equal for =. */
    int f[6], g[6];
    for (int i = 0; i < 6; i++) f[i] = g[i] = 0;
    for (int changed = 1, iter = 0; changed && iter < 50; iter++) {
        changed = 0;
        for (int a = 0; a < 6; a++) for (int b = 0; b < 6; b++) {
            char r = rel[a][b];
            if (r == '>' && f[a] <= g[b]) { f[a] = g[b] + 1; changed = 1; }
            if (r == '<' && g[b] <= f[a]) { g[b] = f[a] + 1; changed = 1; }
            if (r == '=' && f[a] != g[b]) { int m = f[a] > g[b] ? f[a] : g[b]; f[a] = g[b] = m; changed = 1; }
        }
    }
    printf("\nPrecedence functions:\n     ");
    for (int i = 0; i < 6; i++) printf("%3c", T[i]);
    printf("\n  f: "); for (int i = 0; i < 6; i++) printf("%3d", f[i]);
    printf("\n  g: "); for (int i = 0; i < 6; i++) printf("%3d", g[i]);
    printf("\n");

    char input[100];
    snprintf(input, sizeof input, "%s$", argc > 1 ? argv[1] : "i+i*i");
    char stack[100] = "$";                     /* terminals and E (nonterminals) */
    const char *ip = input;
    printf("\n%-14s %-12s %s\n", "STACK", "INPUT", "ACTION");
    for (;;) {
        int top = (int)strlen(stack) - 1, t = top;
        while (stack[t] == 'E') t--;           /* topmost terminal */
        char a = stack[t], b = *ip;
        printf("%-14s %-12s ", stack, ip);
        if (idx(b) < 0) { printf("ERROR: bad symbol %c\n", b); return 1; }
        if (a == '$' && b == '$') {
            if (strcmp(stack, "$E") == 0) { printf("ACCEPT\n"); return 0; }
            printf("ERROR\n"); return 1;
        }
        char r = relation(a, b);
        if (r == '<' || r == '=') {
            size_t n = strlen(stack); stack[n] = b; stack[n + 1] = 0; ip++;
            printf("shift (%c %s %c)\n", a, r == '<' ? "<." : "=.", b);
        } else if (r == '>') {
            /* pop terminals until the one below is related by <. */
            int k = t;
            for (;;) {
                int j = k - 1;
                while (j >= 0 && stack[j] == 'E') j--;
                if (relation(stack[j], stack[k]) == '<') { k = j; break; }
                k = j;
            }
            /* the handle starts just above stack[k] */
            printf("reduce %s -> E\n", stack + k + 1);
            stack[k + 1] = 'E'; stack[k + 2] = 0;
        } else { printf("ERROR: no relation between %c and %c\n", a, b); return 1; }
    }
}
