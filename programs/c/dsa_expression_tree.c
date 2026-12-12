/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.3: Applications of Trees - Expression Tree
 * Builds a binary expression tree from a postfix expression using a
 * stack of subtrees, prints prefix/infix/postfix by traversal, and
 * evaluates it recursively.
 * Build: gcc -Wall -Wextra -std=c11 dsa_expression_tree.c -o dsa_expression_tree
 * Run:   ./dsa_expression_tree        (no input; single-digit operands)
 */
#include <stdio.h>
#include <stdlib.h>
#include <ctype.h>

typedef struct Node { char sym; struct Node *left, *right; } Node;

Node *node(char c, Node *l, Node *r) {
    Node *n = malloc(sizeof *n);
    n->sym = c; n->left = l; n->right = r;
    return n;
}

Node *fromPostfix(const char *p) {
    Node *stack[50];
    int top = -1;
    for (; *p; p++) {
        if (*p == ' ') continue;
        if (isdigit((unsigned char)*p)) stack[++top] = node(*p, NULL, NULL);
        else {
            Node *r = stack[top--], *l = stack[top--];   /* right operand is on top */
            stack[++top] = node(*p, l, r);
        }
    }
    return stack[top];
}

void prefix(const Node *t)  { if (t) { printf("%c ", t->sym); prefix(t->left); prefix(t->right); } }
void postfix(const Node *t) { if (t) { postfix(t->left); postfix(t->right); printf("%c ", t->sym); } }
void infix(const Node *t) {
    if (!t) return;
    if (t->left) printf("(");
    infix(t->left);
    printf("%c", t->sym);
    infix(t->right);
    if (t->left) printf(")");
}

double eval(const Node *t) {
    if (!t->left) return t->sym - '0';
    double a = eval(t->left), b = eval(t->right);
    switch (t->sym) {
    case '+': return a + b;
    case '-': return a - b;
    case '*': return a * b;
    case '/': return a / b;
    }
    return 0;
}

void freeTree(Node *t) { if (t) { freeTree(t->left); freeTree(t->right); free(t); } }

int main(void) {
    const char *exprs[] = {"3 4 + 2 *", "5 1 2 + 4 * + 3 -", "9 3 / 8 2 - *"};
    for (int i = 0; i < 3; i++) {
        Node *t = fromPostfix(exprs[i]);
        printf("Postfix input: %s\n", exprs[i]);
        printf("  prefix : "); prefix(t);  printf("\n");
        printf("  infix  : "); infix(t);   printf("\n");
        printf("  postfix: "); postfix(t); printf("\n");
        printf("  value  = %g\n\n", eval(t));
        freeTree(t);
    }
    return 0;
}
