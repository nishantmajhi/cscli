/* Course: CSC211 Data Structures and Algorithms
 * Unit 5.4: Queue as Linked List
 * Front and rear pointers: enqueue appends at rear, dequeue removes
 * from front, both O(1); no fixed capacity.
 * Build: gcc -Wall -Wextra -std=c11 dsa_queue_linked_list.c -o dsa_queue_linked_list
 * Run:   ./dsa_queue_linked_list        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node { int data; struct Node *next; } Node;
typedef struct { Node *front, *rear; } Queue;

void enqueue(Queue *q, int x) {
    Node *n = malloc(sizeof *n);
    if (!n) { printf("Queue Overflow (no memory)\n"); return; }
    n->data = x;
    n->next = NULL;
    if (q->rear) q->rear->next = n;    /* link after the current rear */
    else q->front = n;                 /* queue was empty */
    q->rear = n;
    printf("enqueue %d\n", x);
}

int dequeue(Queue *q, int *x) {
    if (!q->front) { printf("Queue Underflow\n"); return 0; }
    Node *old = q->front;
    *x = old->data;
    q->front = old->next;
    if (!q->front) q->rear = NULL;     /* queue became empty */
    free(old);
    return 1;
}

void display(const Queue *q) {
    printf("queue (front -> rear): ");
    for (Node *p = q->front; p; p = p->next) printf("%d ", p->data);
    printf("\n");
}

int main(void) {
    Queue q = {NULL, NULL};
    int x;
    enqueue(&q, 3); enqueue(&q, 6); enqueue(&q, 9);
    display(&q);
    dequeue(&q, &x); printf("dequeued %d\n", x);
    enqueue(&q, 12);
    display(&q);
    while (dequeue(&q, &x)) printf("dequeued %d\n", x);
    return 0;
}
