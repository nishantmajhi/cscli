/* Course: CSC211 Data Structures and Algorithms
 * Unit 5.4: Stack as Linked List
 * PUSH inserts a node at the head, POP removes the head: no fixed size,
 * overflow only when malloc fails.
 * Build: gcc -Wall -Wextra -std=c11 dsa_stack_linked_list.c -o dsa_stack_linked_list
 * Run:   ./dsa_stack_linked_list        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node {
    int data;
    struct Node *next;
} Node;

void push(Node **top, int x) {
    Node *n = malloc(sizeof *n);
    if (n == NULL) { printf("Stack Overflow (no memory)\n"); return; }
    n->data = x;
    n->next = *top;      /* new node points to old top */
    *top = n;
    printf("push %d\n", x);
}

int pop(Node **top, int *x) {
    if (*top == NULL) { printf("Stack Underflow\n"); return 0; }
    Node *old = *top;
    *x = old->data;
    *top = old->next;
    free(old);
    return 1;
}

void display(const Node *top) {
    printf("stack (top -> bottom): ");
    for (; top; top = top->next) printf("%d ", top->data);
    printf("\n");
}

int main(void) {
    Node *top = NULL;
    int x;
    push(&top, 5);
    push(&top, 15);
    push(&top, 25);
    push(&top, 35);
    display(top);
    if (top) printf("peek -> %d\n", top->data);
    while (pop(&top, &x)) printf("popped %d\n", x);   /* last call reports underflow */
    display(top);
    return 0;
}
