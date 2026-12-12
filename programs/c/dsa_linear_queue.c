/* Course: CSC211 Data Structures and Algorithms
 * Unit 3.1-3.2: Queue as an ADT, Primitive Operations, Linear Queue
 * ENQUEUE at rear, DEQUEUE from front, with overflow/underflow checks;
 * shows the drawback that freed front slots cannot be reused.
 * Build: gcc -Wall -Wextra -std=c11 dsa_linear_queue.c -o dsa_linear_queue
 * Run:   ./dsa_linear_queue        (no input)
 */
#include <stdio.h>

#define MAX 5

typedef struct {
    int items[MAX];
    int front, rear;     /* front: first element; rear: last element */
} Queue;

void init(Queue *q) { q->front = 0; q->rear = -1; }
int isEmpty(const Queue *q) { return q->front > q->rear; }
int isFull(const Queue *q) { return q->rear == MAX - 1; }

void enqueue(Queue *q, int x) {
    if (isFull(q)) { printf("  enqueue %d: Queue Overflow (rear = MAX-1)\n", x); return; }
    q->items[++q->rear] = x;
    printf("  enqueued %d\n", x);
}

int dequeue(Queue *q, int *x) {
    if (isEmpty(q)) { printf("  dequeue: Queue Underflow\n"); return 0; }
    *x = q->items[q->front++];
    return 1;
}

void display(const Queue *q) {
    printf("  queue (front -> rear): ");
    for (int i = q->front; i <= q->rear; i++) printf("%d ", q->items[i]);
    printf("[front=%d rear=%d]\n", q->front, q->rear);
}

int main(void) {
    Queue q;
    int x;
    init(&q);
    for (int v = 1; v <= 5; v++) enqueue(&q, v * 11);
    display(&q);
    dequeue(&q, &x); printf("  dequeued %d\n", x);
    dequeue(&q, &x); printf("  dequeued %d\n", x);
    display(&q);
    enqueue(&q, 66);     /* fails although two slots are free: use a circular queue */
    while (dequeue(&q, &x)) printf("  dequeued %d\n", x);
    display(&q);
    return 0;
}
