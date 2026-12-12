/* Course: CSC211 Data Structures and Algorithms
 * Unit 2.2: Conversion from Infix to Postfix Expression
 * Operator-stack algorithm with precedence (^ > * / > + -), right
 * associativity of ^, and parentheses; prints the trace table.
 * Build: gcc -Wall -Wextra -std=c11 dsa_infix_to_postfix.c -o dsa_infix_to_postfix
 * Run:   ./dsa_infix_to_postfix        (no input; single-letter/digit operands)
 */
#include <stdio.h>
#include <ctype.h>
#include <string.h>

int prec(char op) {
    switch (op) {
    case '^': return 3;
    case '*': case '/': case '%': return 2;
    case '+': case '-': return 1;
    }
    return 0;            /* '(' has the lowest precedence inside the stack */
}

void infixToPostfix(const char *in, char *out) {
    char stack[100];
    int top = -1, k = 0;
    printf("%-6s %-15s %s\n", "Symbol", "Stack", "Postfix");
    for (int i = 0; in[i]; i++) {
        char c = in[i];
        if (c == ' ') continue;
        if (isalnum((unsigned char)c)) {
            out[k++] = c;                                 /* operand goes straight out */
        } else if (c == '(') {
            stack[++top] = c;
        } else if (c == ')') {
            while (top >= 0 && stack[top] != '(') out[k++] = stack[top--];
            top--;                                        /* discard '(' */
        } else {
            /* pop operators of higher precedence (or equal, if left-associative) */
            while (top >= 0 && stack[top] != '(' &&
                   (prec(stack[top]) > prec(c) || (prec(stack[top]) == prec(c) && c != '^')))
                out[k++] = stack[top--];
            stack[++top] = c;
        }
        out[k] = '\0';
        printf("%-6c %-15.*s %s\n", c, top + 1, stack, out);
    }
    while (top >= 0) out[k++] = stack[top--];
    out[k] = '\0';
}

int main(void) {
    const char *exprs[] = {"A+B*C", "(A+B)*C", "A+(B*C-(D/E^F)*G)*H", "A^B^C", "2*(3+4)-5/1"};
    char post[100];
    for (int i = 0; i < 5; i++) {
        printf("Infix: %s\n", exprs[i]);
        infixToPostfix(exprs[i], post);
        printf("=> Postfix: %s\n\n", post);
    }
    return 0;
}
