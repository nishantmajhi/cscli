/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.3: Heap Sort
 * Build a max-heap in the array (heapify from the last internal node),
 * then repeatedly swap the root (maximum) to the end and sift down.
 * O(n log n) in all cases, in place, not stable.
 * Build: gcc -Wall -Wextra -std=c11 dsa_heap_sort.c -o dsa_heap_sort
 * Run:   ./dsa_heap_sort        (no input)
 */
#include <stdio.h>

void print(const char *label, const int a[], int n) {
    printf("%-22s", label);
    for (int i = 0; i < n; i++) printf("%3d", a[i]);
    printf("\n");
}

/* Sift a[i] down within a[0..n-1]; children of i are 2i+1 and 2i+2 */
void siftDown(int a[], int n, int i) {
    while (2 * i + 1 < n) {
        int child = 2 * i + 1;
        if (child + 1 < n && a[child + 1] > a[child]) child++;   /* larger child */
        if (a[i] >= a[child]) break;
        int t = a[i]; a[i] = a[child]; a[child] = t;
        i = child;
    }
}

int main(void) {
    int a[] = {25, 57, 48, 37, 12, 92, 86, 33};
    int n = sizeof a / sizeof a[0];
    print("Input:", a, n);
    for (int i = n / 2 - 1; i >= 0; i--) siftDown(a, n, i);      /* build heap: O(n) */
    print("Max-heap:", a, n);
    for (int end = n - 1; end > 0; end--) {
        int t = a[0]; a[0] = a[end]; a[end] = t;                   /* move max to the end */
        siftDown(a, end, 0);
        char label[32];
        snprintf(label, sizeof label, "after placing %d:", a[end]);
        print(label, a, n);
    }
    print("Sorted:", a, n);
    return 0;
}
