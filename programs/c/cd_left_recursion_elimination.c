/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Problem of Left Recursion - elimination of immediate left recursion
 * Rewrites A -> A a1 | ... | A am | b1 | ... | bn as
 *   A  -> b1 A' | ... | bn A'
 *   A' -> a1 A' | ... | am A' | epsilon
 * for each production read in the form  A->alt|alt|...  (symbols may be words).
 * Build: gcc -Wall -std=c11 cd_left_recursion_elimination.c -o leftrec
 * Run:   ./leftrec        (built-in examples; or give productions as arguments,
 *                          e.g. ./leftrec "E->E+T|T" "S->Sa|Sb|c|d")
 */
#include <stdio.h>
#include <string.h>

static void eliminate(const char *prod) {
    char nt[16], rest[256];
    if (sscanf(prod, " %15[^-]->%255s", nt, rest) != 2) { printf("bad production: %s\n", prod); return; }
    char *alpha[16], *beta[16];
    int na = 0, nb = 0;
    size_t ntlen = strlen(nt);
    for (char *alt = strtok(rest, "|"); alt; alt = strtok(NULL, "|")) {
        if (strncmp(alt, nt, ntlen) == 0 && na < 16) alpha[na++] = alt + ntlen;   /* A -> A alpha */
        else if (nb < 16) beta[nb++] = alt;                                     /* A -> beta */
    }
    printf("Input : %s\n", prod);
    if (na == 0) { printf("Output: no immediate left recursion\n\n"); return; }
    if (nb == 0) { printf("Output: every alternative is left recursive - no terminating rule!\n\n"); return; }
    printf("Output: %s -> ", nt);
    for (int i = 0; i < nb; i++) printf("%s%s%s'", i ? " | " : "", strcmp(beta[i], "#") ? beta[i] : "", nt);
    printf("\n        %s' -> ", nt);
    for (int i = 0; i < na; i++) printf("%s%s'", alpha[i], nt), printf(" | ");
    printf("#     (# = epsilon)\n\n");
}

int main(int argc, char **argv) {
    const char *examples[] = { "E->E+T|T", "T->T*F|F", "S->Sa|Sb|c|d", "A->Ac|Sd|#", "F->(E)|id" };
    if (argc > 1) for (int i = 1; i < argc; i++) eliminate(argv[i]);
    else for (size_t i = 0; i < sizeof examples / sizeof *examples; i++) eliminate(examples[i]);
    return 0;
}
