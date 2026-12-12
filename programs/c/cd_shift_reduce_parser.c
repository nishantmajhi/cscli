/* Course: CSC376 Compiler Design and Construction
 * Unit 2.2: Bottom-up parsing - shift-reduce parsing
 * A simple shift-reduce parser for E -> E+E | E*E | (E) | id that reduces
 * whenever the top of the stack holds a handle, using operator precedence
 * (* over +, left associativity) to decide between shift and reduce. Prints
 * the stack, the remaining input and each action.
 * Build: gcc -Wall -std=c11 cd_shift_reduce_parser.c -o shiftreduce
 * Run:   ./shiftreduce ["id+id*id"]
 */
#include <stdio.h>
#include <string.h>

static char stack[100][4];          /* each entry: "E", "id", "+", ... */
static int top = -1;
static const char *ip;

static void show(const char *action) {
    char s[200] = "$";
    for (int i = 0; i <= top; i++) strcat(s, stack[i]);
    printf("%-18s %-16s %s\n", s, *ip ? ip : "$", action);
}
static int prec(char op) { return op == '*' ? 2 : op == '+' ? 1 : 0; }
static char next_op(void) { return *ip == '+' || *ip == '*' ? *ip : (*ip == ')' || !*ip ? '$' : 0); }

/* try to reduce a handle at the top of the stack; returns 1 if reduced */
static int reduce(int force_ops) {
    if (top >= 0 && strcmp(stack[top], "id") == 0) {
        strcpy(stack[top], "E"); show("reduce E -> id"); return 1;
    }
    if (top >= 2 && !strcmp(stack[top - 2], "(") && !strcmp(stack[top - 1], "E") && !strcmp(stack[top], ")")) {
        top -= 2; strcpy(stack[top], "E"); show("reduce E -> (E)"); return 1;
    }
    if (top >= 2 && !strcmp(stack[top - 2], "E") && !strcmp(stack[top], "E") &&
        (stack[top - 1][0] == '+' || stack[top - 1][0] == '*')) {
        char op = stack[top - 1][0];
        char la = next_op();
        /* reduce if the operator on the stack has precedence >= lookahead (left assoc) */
        if (force_ops || la == '$' || prec(op) >= prec(la)) {
            top -= 2; strcpy(stack[top], "E");
            show(op == '+' ? "reduce E -> E+E" : "reduce E -> E*E");
            return 1;
        }
    }
    return 0;
}

int main(int argc, char **argv) {
    ip = argc > 1 ? argv[1] : "id+id*id";
    printf("Grammar: E -> E+E | E*E | (E) | id\n\n%-18s %-16s %s\n", "STACK", "INPUT", "ACTION");
    show("");
    for (;;) {
        while (reduce(0)) ;
        if (!*ip) break;
        if (strncmp(ip, "id", 2) == 0) { strcpy(stack[++top], "id"); ip += 2; show("shift id"); }
        else if (strchr("+*()", *ip)) { stack[++top][0] = *ip++; stack[top][1] = 0; char a[16]; sprintf(a, "shift %c", stack[top][0]); show(a); }
        else { show("ERROR: invalid symbol"); return 1; }
    }
    if (top == 0 && strcmp(stack[0], "E") == 0) { show("ACCEPT"); return 0; }
    show("ERROR: cannot reduce to E");
    return 1;
}
