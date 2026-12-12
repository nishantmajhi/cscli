/* Course: CSC211 Data Structures and Algorithms
 * Unit 2.2: Evaluation of Postfix Expressions
 * Scan left to right: push operands; on an operator pop op2 then op1,
 * push op1 <op> op2. Tokens are space-separated so numbers may have
 * several digits. Prints the operand stack after each token.
 * Build: gcc -Wall -Wextra -std=c11 dsa_postfix_evaluation.c -o dsa_postfix_evaluation -lm
 * Run:   ./dsa_postfix_evaluation        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>

double apply(char op, double a, double b) {
    switch (op) {
    case '+': return a + b;
    case '-': return a - b;
    case '*': return a * b;
    case '/': return a / b;
    case '^': return pow(a, b);
    }
    return 0;
}

int evaluate(const char *expr, double *result) {
    double stack[50];
    int top = -1;
    char buf[200];
    strncpy(buf, expr, sizeof buf - 1);
    buf[sizeof buf - 1] = '\0';
    for (char *tok = strtok(buf, " "); tok; tok = strtok(NULL, " ")) {
        if (isdigit((unsigned char)tok[0]) || (tok[0] == '-' && tok[1])) {
            stack[++top] = atof(tok);
        } else {
            if (top < 1) { printf("  error: not enough operands for %s\n", tok); return 0; }
            double op2 = stack[top--], op1 = stack[top--];   /* order matters for - / ^ */
            stack[++top] = apply(tok[0], op1, op2);
        }
        printf("  %-4s stack:", tok);
        for (int i = 0; i <= top; i++) printf(" %g", stack[i]);
        printf("\n");
    }
    if (top != 0) { printf("  error: malformed expression\n"); return 0; }
    *result = stack[0];
    return 1;
}

int main(void) {
    const char *exprs[] = {"6 2 3 + - 3 8 2 / + * 2 ^ 3 +", "5 1 2 + 4 * + 3 -", "10 2 8 * + 3 -", "2 3 4 * +"};
    for (int i = 0; i < 4; i++) {
        double r;
        printf("Postfix: %s\n", exprs[i]);
        if (evaluate(exprs[i], &r)) printf("  => value = %g\n\n", r);
    }
    return 0;
}
