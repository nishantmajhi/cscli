/* Course: CSC211 Data Structures and Algorithms
 * Unit 3.2: Circular Queue
 * Indices wrap around with (i + 1) % MAX so freed slots are reused;
 * a count field distinguishes full from empty.
 * Build: gcc -Wall -Wextra -std=c11 dsa_circular_queue.c -o dsa_circular_queue
 * Run:   ./dsa_circular_queue        (no input)
 */
#include <stdio.h>

#define MAX 5

typedef struct {
    int items[MAX];
    int front, rear, count;
} CQueue;

void init(CQueue *q) { q->front = 0; q->rear = MAX - 1; q->count = 0; }

int enqueue(CQueue *q, int x) {
    if (q->count == MAX) { printf("  enqueue %d: Queue Full\n", x); return 0; }
    q->rear = (q->rear + 1) % MAX;        /* wrap around */
    q->items[q->rear] = x;
    q->count++;
    printf("  enqueued %d at index %d\n", x, q->rear);
    return 1;
}

int dequeue(CQueue *q, int *x) {
    if (q->count == 0) { printf("  dequeue: Queue Empty\n"); return 0; }
    *x = q->items[q->front];
    q->front = (q->front + 1) % MAX;
    q->count--;
    return 1;
}

void display(const CQueue *q) {
    printf("  queue (front -> rear): ");
    for (int i = 0, idx = q->front; i < q->count; i++, idx = (idx + 1) % MAX) printf("%d ", q->items[idx]);
    printf("[front=%d rear=%d count=%d]\n", q->front, q->rear, q->count);
}

int main(void) {
    CQueue q;
    int x;
    init(&q);
    for (int v = 1; v <= 6; v++) enqueue(&q, v * 10);   /* 6th fails */
    display(&q);
    for (int i = 0; i < 3; i++) { dequeue(&q, &x); printf("  dequeued %d\n", x); }
    display(&q);
    enqueue(&q, 70);      /* reuses index 0 */
    enqueue(&q, 80);
    enqueue(&q, 90);
    display(&q);
    while (dequeue(&q, &x)) printf("  dequeued %d\n", x);
    return 0;
}
