/* Course: CSC211 Data Structures and Algorithms
 * Unit 2.2: Evaluation of Prefix Expressions
 * Scan right to left: push operands; on an operator pop op1 then op2,
 * push op1 <op> op2. Tokens are space-separated.
 * Build: gcc -Wall -Wextra -std=c11 dsa_prefix_evaluation.c -o dsa_prefix_evaluation -lm
 * Run:   ./dsa_prefix_evaluation        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>

int main(void) {
    const char *exprs[] = {"+ - * 2 3 5 / ^ 2 3 4", "- + 7 * 4 5 + 2 0", "* + 2 3 - 10 4", "/ 20 + 1 3"};
    for (int e = 0; e < 4; e++) {
        char buf[200], *tok[50];
        int n = 0;
        strcpy(buf, exprs[e]);
        for (char *t = strtok(buf, " "); t; t = strtok(NULL, " ")) tok[n++] = t;

        double stack[50];
        int top = -1;
        printf("Prefix: %s\n", exprs[e]);
        for (int i = n - 1; i >= 0; i--) {             /* right to left */
            if (isdigit((unsigned char)tok[i][0])) {
                stack[++top] = atof(tok[i]);
            } else {
                double op1 = stack[top--], op2 = stack[top--];   /* op1 is popped first */
                double r = 0;
                switch (tok[i][0]) {
                case '+': r = op1 + op2; break;
                case '-': r = op1 - op2; break;
                case '*': r = op1 * op2; break;
                case '/': r = op1 / op2; break;
                case '^': r = pow(op1, op2); break;
                }
                stack[++top] = r;
            }
            printf("  %-3s stack:", tok[i]);
            for (int k = 0; k <= top; k++) printf(" %g", stack[k]);
            printf("\n");
        }
        printf("  => value = %g\n\n", stack[0]);
    }
    return 0;
}
