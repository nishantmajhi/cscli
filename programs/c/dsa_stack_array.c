/* Course: CSC211 Data Structures and Algorithms
 * Unit 2.1: Stack as an ADT, Stack Operations (array implementation)
 * PUSH, POP, PEEK, isEmpty, isFull with overflow/underflow checks,
 * then an application: reversing a string and decimal-to-binary.
 * Build: gcc -Wall -Wextra -std=c11 dsa_stack_array.c -o dsa_stack_array
 * Run:   ./dsa_stack_array        (no input)
 */
#include <stdio.h>

#define MAX 5

typedef struct {
    int items[MAX];
    int top;             /* index of the top element, -1 when empty */
} Stack;

void init(Stack *s) { s->top = -1; }
int isEmpty(const Stack *s) { return s->top == -1; }
int isFull(const Stack *s) { return s->top == MAX - 1; }

int push(Stack *s, int x) {
    if (isFull(s)) { printf("  push %d: Stack Overflow\n", x); return 0; }
    s->items[++s->top] = x;
    return 1;
}

int pop(Stack *s, int *x) {
    if (isEmpty(s)) { printf("  pop: Stack Underflow\n"); return 0; }
    *x = s->items[s->top--];
    return 1;
}

int peek(const Stack *s, int *x) {
    if (isEmpty(s)) return 0;
    *x = s->items[s->top];
    return 1;
}

void display(const Stack *s) {
    printf("  stack (bottom -> top): ");
    for (int i = 0; i <= s->top; i++) printf("%d ", s->items[i]);
    printf("%s\n", isEmpty(s) ? "(empty)" : "");
}

int main(void) {
    Stack s;
    int x;
    init(&s);
    for (int v = 10; v <= 60; v += 10) push(&s, v);   /* 6th push overflows */
    display(&s);
    if (peek(&s, &x)) printf("  peek -> %d\n", x);
    for (int i = 0; i < 6; i++)
        if (pop(&s, &x)) printf("  popped %d\n", x);
    display(&s);

    /* Application 1: reverse a string (LIFO order) */
    char word[] = "STACK", rev[sizeof word];
    char cs[16];
    int top = -1, k = 0;
    for (int i = 0; word[i]; i++) cs[++top] = word[i];
    while (top >= 0) rev[k++] = cs[top--];
    rev[k] = '\0';
    printf("\nReverse of %s = %s\n", word, rev);

    /* Application 2: decimal to binary with the stack ADT */
    init(&s);
    int n = 25;
    printf("%d in binary = ", n);
    while (n > 0) { push(&s, n % 2); n /= 2; }   /* 25 needs 5 bits = MAX */
    while (!isEmpty(&s)) { pop(&s, &x); printf("%d", x); }
    printf("\n");
    return 0;
}
