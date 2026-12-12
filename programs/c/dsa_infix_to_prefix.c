/* Course: CSC211 Data Structures and Algorithms
 * Unit 2.2: Conversion from Infix to Prefix Expression
 * Scan the infix expression from right to left with an operator stack
 * (the mirror image of infix-to-postfix), then reverse the output.
 * Build: gcc -Wall -Wextra -std=c11 dsa_infix_to_prefix.c -o dsa_infix_to_prefix
 * Run:   ./dsa_infix_to_prefix        (no input; single-letter/digit operands)
 */
#include <stdio.h>
#include <ctype.h>
#include <string.h>

int prec(char op) {
    if (op == '^') return 3;
    if (op == '*' || op == '/') return 2;
    if (op == '+' || op == '-') return 1;
    return 0;
}

void infixToPrefix(const char *in, char *out) {
    char stack[100], rev[100];
    int top = -1, k = 0;
    for (int i = (int)strlen(in) - 1; i >= 0; i--) {   /* right to left */
        char c = in[i];
        if (c == ' ') continue;
        if (isalnum((unsigned char)c)) rev[k++] = c;
        else if (c == ')') stack[++top] = c;           /* roles of brackets swap */
        else if (c == '(') {
            while (top >= 0 && stack[top] != ')') rev[k++] = stack[top--];
            top--;
        } else {
            /* scanning backwards: pop strictly higher precedence, but for the
             * right-associative ^ also pop equal precedence */
            while (top >= 0 && stack[top] != ')' &&
                   (prec(stack[top]) > prec(c) || (c == '^' && prec(stack[top]) == prec(c))))
                rev[k++] = stack[top--];
            stack[++top] = c;
        }
    }
    while (top >= 0) rev[k++] = stack[top--];
    for (int i = 0; i < k; i++) out[i] = rev[k - 1 - i];   /* reverse */
    out[k] = '\0';
}

int main(void) {
    const char *exprs[] = {"A+B*C", "(A+B)*C", "A-B+C", "A^B^C", "(A-B/C)*(A/K-L)", "A+(B*C-(D/E^F)*G)*H"};
    char pre[100];
    for (int i = 0; i < 6; i++) {
        infixToPrefix(exprs[i], pre);
        printf("Infix: %-22s Prefix: %s\n", exprs[i], pre);
    }
    return 0;
}
