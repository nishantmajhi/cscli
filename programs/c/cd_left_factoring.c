/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Left Factoring
 * Finds the longest common prefix shared by two or more alternatives of a
 * nonterminal and factors it out: A -> a b1 | a b2 | g  becomes
 * A -> a A' | g,  A' -> b1 | b2. Repeats until no two alternatives share
 * a first symbol (new nonterminals are named A', A'', ...).
 * Build: gcc -Wall -std=c11 cd_left_factoring.c -o leftfactor
 * Run:   ./leftfactor     (built-in examples; or ./leftfactor "S->iEtS|iEtSeS|a")
 */
#include <stdio.h>
#include <string.h>

#define MAXR 20
#define MAXA 10
static char lhs[MAXR][32];
static char alts[MAXR][MAXA][64];
static int nalt[MAXR], nrules;

static int common_prefix(const char *a, const char *b) {
    int n = 0;
    while (a[n] && a[n] == b[n]) n++;
    return n;
}

static void factor(int r) {
    for (;;) {
        /* find the group of alternatives sharing the longest prefix with alt i */
        int best = 0, bi = -1;
        for (int i = 0; i < nalt[r]; i++)
            for (int j = i + 1; j < nalt[r]; j++) {
                int p = common_prefix(alts[r][i], alts[r][j]);
                if (p > best) { best = p; bi = i; }
            }
        if (best == 0) return;
        /* the prefix common to ALL alternatives that start like alt bi */
        char prefix[64];
        int plen = best;
        for (int j = 0; j < nalt[r]; j++) {
            if (j == bi) continue;
            int p = common_prefix(alts[r][bi], alts[r][j]);
            if (p > 0 && p < plen) plen = p;
        }
        strncpy(prefix, alts[r][bi], plen); prefix[plen] = '\0';

        int nr = nrules++;
        char newname[32];
        strncpy(newname, lhs[r], 30); newname[30] = '\0';
        strcat(newname, "'");
        strcpy(lhs[nr], newname);
        nalt[nr] = 0;
        char keep[MAXA][64]; int nk = 0;
        for (int j = 0; j < nalt[r]; j++) {
            if (strncmp(alts[r][j], prefix, plen) == 0) {
                const char *rest = alts[r][j] + plen;
                strcpy(alts[nr][nalt[nr]++], *rest ? rest : "#");
            } else strcpy(keep[nk++], alts[r][j]);
        }
        strcpy(keep[nk], prefix);
        strncat(keep[nk], lhs[nr], 63 - strlen(keep[nk]));
        nk++;
        for (int j = 0; j < nk; j++) strcpy(alts[r][j], keep[j]);
        nalt[r] = nk;
        factor(nr);                      /* the new rule may need factoring too */
    }
}

static void run(const char *prod) {
    char buf[256];
    strncpy(buf, prod, 255); buf[255] = '\0';
    char *arrow = strstr(buf, "->");
    if (!arrow) { printf("bad production %s\n", prod); return; }
    *arrow = '\0';
    nrules = 1;
    strncpy(lhs[0], buf, 15); lhs[0][15] = '\0';
    nalt[0] = 0;
    for (char *a = strtok(arrow + 2, "|"); a && nalt[0] < MAXA; a = strtok(NULL, "|")) strcpy(alts[0][nalt[0]++], a);
    factor(0);
    printf("Input : %s\nOutput:\n", prod);
    for (int r = 0; r < nrules; r++) {
        printf("   %s -> ", lhs[r]);
        for (int j = 0; j < nalt[r]; j++) printf("%s%s", j ? " | " : "", alts[r][j]);
        printf("\n");
    }
    printf("\n");
}

int main(int argc, char **argv) {
    const char *examples[] = { "S->iEtS|iEtSeS|a", "A->abc|abd|aef|g", "X->aB|aC|aBd" };
    if (argc > 1) for (int i = 1; i < argc; i++) run(argv[i]);
    else for (size_t i = 0; i < sizeof examples / sizeof *examples; i++) run(examples[i]);
    printf("(# = epsilon; i=if, t=then, e=else, E=expression in the first example)\n");
    return 0;
}
