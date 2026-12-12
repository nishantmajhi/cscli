/* Course: CSC376 Compiler Design and Construction
 * Unit 4.1: Implementations of three-address code - quadruples, triples, indirect triples
 * Translates an assignment (operator-precedence parsing with two stacks)
 * into the three representations:
 *   quadruple (op, arg1, arg2, result), triple (op, arg1, arg2) where
 *   results are referred to by position (n), and indirect triples (a list
 *   of pointers to triples, so code can be reordered without renumbering).
 * Build: gcc -Wall -std=c11 cd_quadruples_triples.c -o quads
 * Run:   ./quads ["a = b * -c + b * -c"]
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

typedef struct { char op[8], arg1[16], arg2[16], result[16]; } Quad;
static Quad q[50];
static int nq = 0;

/* operand stack holds names; a name "(k)" refers to triple k */
static char opnd[50][16]; static int no = 0;
static char optr[50];     static int nop = 0;

static int prec(char c) { return c == 'u' ? 3 : (c == '*' || c == '/') ? 2 : (c == '+' || c == '-') ? 1 : 0; }

static void apply(void) {
    char op = optr[--nop];
    Quad *x = &q[nq];
    if (op == 'u') {                               /* unary minus */
        strcpy(x->op, "minus"); strcpy(x->arg1, opnd[--no]); x->arg2[0] = 0;
    } else {
        x->op[0] = op; x->op[1] = 0;
        strcpy(x->arg2, opnd[--no]); strcpy(x->arg1, opnd[--no]);
    }
    sprintf(x->result, "t%d", nq + 1);
    sprintf(opnd[no++], "#%d", nq);                /* refer to the instruction */
    nq++;
}

int main(int argc, char **argv) {
    const char *s = argc > 1 ? argv[1] : "a = b * -c + b * -c";
    char lhs[16];
    int n = 0;
    while (isspace((unsigned char)*s)) s++;
    while (isalnum((unsigned char)*s) && n < 11) lhs[n++] = *s++;
    lhs[n] = 0;
    while (*s && *s != '=') s++;
    if (*s) s++;
    int expect_operand = 1;
    for (; *s; s++) {
        if (isspace((unsigned char)*s)) continue;
        if (isalnum((unsigned char)*s)) {
            n = 0;
            while (isalnum((unsigned char)*s) && n < 11) opnd[no][n++] = *s++;
            opnd[no++][n] = 0; s--;
            expect_operand = 0;
        } else if (*s == '(') { optr[nop++] = '('; expect_operand = 1; }
        else if (*s == ')') { while (nop && optr[nop - 1] != '(') apply(); nop--; expect_operand = 0; }
        else {
            char op = (*s == '-' && expect_operand) ? 'u' : *s;
            /* unary minus is right associative; binary operators left associative */
            while (nop && optr[nop - 1] != '(' && (op == 'u' ? prec(optr[nop - 1]) > prec(op) : prec(optr[nop - 1]) >= prec(op))) apply();
            optr[nop++] = op;
            expect_operand = 1;
        }
    }
    while (nop) apply();
    /* final copy instruction */
    strcpy(q[nq].op, "="); strcpy(q[nq].arg1, opnd[--no]); q[nq].arg2[0] = 0; strcpy(q[nq].result, lhs); nq++;

    char a1[24], a2[24];
    printf("Statement: %s\n\nThree-address code:\n", argc > 1 ? argv[1] : "a = b * -c + b * -c");
    for (int i = 0; i < nq; i++) {
        const char *x = q[i].arg1[0] == '#' ? q[strtol(q[i].arg1 + 1, NULL, 10)].result : q[i].arg1;
        const char *y = q[i].arg2[0] == '#' ? q[strtol(q[i].arg2 + 1, NULL, 10)].result : q[i].arg2;
        if (!strcmp(q[i].op, "=")) printf("    %s = %s\n", q[i].result, x);
        else if (!strcmp(q[i].op, "minus")) printf("    %s = minus %s\n", q[i].result, x);
        else printf("    %s = %s %s %s\n", q[i].result, x, q[i].op, y);
    }

    printf("\nQuadruples:\n  %-4s %-6s %-6s %-6s %-6s\n", "", "op", "arg1", "arg2", "result");
    for (int i = 0; i < nq; i++) {
        strcpy(a1, q[i].arg1[0] == '#' ? q[strtol(q[i].arg1 + 1, NULL, 10)].result : q[i].arg1);
        strcpy(a2, q[i].arg2[0] == '#' ? q[strtol(q[i].arg2 + 1, NULL, 10)].result : q[i].arg2);
        printf("  (%d)  %-6s %-6s %-6s %-6s\n", i, q[i].op, a1, a2, q[i].result);
    }

    printf("\nTriples (results named by position):\n  %-4s %-6s %-6s %-6s\n", "", "op", "arg1", "arg2");
    for (int i = 0; i < nq; i++) {
        /* in a triple, the assignment a = x becomes (=, a, x) */
        if (!strcmp(q[i].op, "=")) { strcpy(a1, q[i].result); strcpy(a2, q[i].arg1); }
        else { strcpy(a1, q[i].arg1); strcpy(a2, q[i].arg2); }
        if (a1[0] == '#') { int k = atoi(a1 + 1); sprintf(a1, "(%d)", k); }
        if (a2[0] == '#') { int k = atoi(a2 + 1); sprintf(a2, "(%d)", k); }
        printf("  (%d)  %-6s %-6s %-6s\n", i, q[i].op, a1, a2);
    }

    printf("\nIndirect triples (instruction list points into the triple table):\n");
    for (int i = 0; i < nq; i++) printf("  instruction %2d -> triple (%d)\n", 35 + i, i);
    return 0;
}
