/* Course: CSC211 Data Structures and Algorithms
 * Unit 2.1: Stack Applications - checking balanced brackets
 * Push every opening bracket; each closing bracket must match the top.
 * Build: gcc -Wall -Wextra -std=c11 dsa_balanced_parentheses.c -o dsa_balanced_parentheses
 * Run:   ./dsa_balanced_parentheses        (no input)
 */
#include <stdio.h>

int matches(char open, char close) {
    return (open == '(' && close == ')') || (open == '[' && close == ']') || (open == '{' && close == '}');
}

/* returns -1 when balanced, otherwise the index of the first error */
int check(const char *s) {
    char stack[100];
    int top = -1, i;
    for (i = 0; s[i]; i++) {
        char c = s[i];
        if (c == '(' || c == '[' || c == '{') stack[++top] = c;
        else if (c == ')' || c == ']' || c == '}') {
            if (top < 0 || !matches(stack[top], c)) return i;   /* unmatched closer */
            top--;
        }
    }
    return top < 0 ? -1 : i;   /* leftover openers: error at end of string */
}

int main(void) {
    const char *tests[] = {"{a+(b*c)-[d/e]}", "((a+b)", "(a+b]*c", "{[()()]}", "a+b)", "if (x[i] > 0) { y = (x[i]); }"};
    for (int i = 0; i < 6; i++) {
        int pos = check(tests[i]);
        if (pos < 0) printf("%-32s balanced\n", tests[i]);
        else printf("%-32s NOT balanced (problem at position %d)\n", tests[i], pos);
    }
    return 0;
}
