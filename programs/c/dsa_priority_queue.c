/* Course: CSC211 Data Structures and Algorithms
 * Unit 3.2: Priority Queue
 * (1) Unordered array: O(1) insert, O(n) delete-max.
 * (2) Binary max-heap: O(log n) insert and delete-max.
 * Tasks with priorities are served highest priority first.
 * Build: gcc -Wall -Wextra -std=c11 dsa_priority_queue.c -o dsa_priority_queue
 * Run:   ./dsa_priority_queue        (no input)
 */
#include <stdio.h>
#include <string.h>

#define MAX 20

typedef struct { char task[16]; int priority; } Item;

/* ---------- array implementation ---------- */
Item arr[MAX];
int arrSize = 0;

void arrInsert(const char *t, int p) { strcpy(arr[arrSize].task, t); arr[arrSize++].priority = p; }

Item arrDeleteMax(void) {
    int best = 0;
    for (int i = 1; i < arrSize; i++) if (arr[i].priority > arr[best].priority) best = i;
    Item it = arr[best];
    arr[best] = arr[--arrSize];        /* fill the hole with the last item */
    return it;
}

/* ---------- heap implementation ---------- */
Item heap[MAX + 1];                    /* 1-based: children of i are 2i and 2i+1 */
int heapSize = 0;

void heapInsert(const char *t, int p) {
    int i = ++heapSize;
    while (i > 1 && heap[i / 2].priority < p) {   /* sift up */
        heap[i] = heap[i / 2];
        i /= 2;
    }
    strcpy(heap[i].task, t);
    heap[i].priority = p;
}

Item heapDeleteMax(void) {
    Item top = heap[1], last = heap[heapSize--];
    int i = 1;
    while (2 * i <= heapSize) {                    /* sift down */
        int c = 2 * i;
        if (c < heapSize && heap[c + 1].priority > heap[c].priority) c++;
        if (last.priority >= heap[c].priority) break;
        heap[i] = heap[c];
        i = c;
    }
    heap[i] = last;
    return top;
}

int main(void) {
    const char *tasks[] = {"print", "email", "backup", "compile", "music", "update"};
    int prio[] = {3, 5, 1, 9, 2, 7};
    for (int i = 0; i < 6; i++) { arrInsert(tasks[i], prio[i]); heapInsert(tasks[i], prio[i]); }

    printf("Array priority queue serves:  ");
    while (arrSize > 0) { Item it = arrDeleteMax(); printf("%s(%d) ", it.task, it.priority); }
    printf("\nHeap priority queue serves:   ");
    while (heapSize > 0) { Item it = heapDeleteMax(); printf("%s(%d) ", it.task, it.priority); }
    printf("\n");
    return 0;
}
