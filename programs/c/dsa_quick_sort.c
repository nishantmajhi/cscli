/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.3: Divide and Conquer Sorting - Quick Sort
 * Partition around a pivot (first element, Hoare-style scan as in
 * Langsam/Tenenbaum) so smaller keys go left and larger go right, then
 * sort both parts. Average O(n log n), worst O(n^2), in place, not stable.
 * Build: gcc -Wall -Wextra -std=c11 dsa_quick_sort.c -o dsa_quick_sort
 * Run:   ./dsa_quick_sort        (no input)
 */
#include <stdio.h>

int n;
long comparisons;

void print(const int a[]) { for (int i = 0; i < n; i++) printf("%3d", a[i]); printf("\n"); }

void swap(int *x, int *y) { int t = *x; *x = *y; *y = t; }

int partition(int a[], int lb, int ub) {
    int pivot = a[lb], down = lb, up = ub;
    while (down < up) {
        while (down < ub && a[down] <= pivot) { down++; comparisons++; }   /* move right */
        while (a[up] > pivot) { up--; comparisons++; }                     /* move left */
        if (down < up) swap(&a[down], &a[up]);
    }
    swap(&a[lb], &a[up]);            /* pivot goes to its final position */
    return up;
}

void quickSort(int a[], int lb, int ub) {
    if (lb >= ub) return;
    int j = partition(a, lb, ub);
    printf("  pivot %2d -> index %d: ", a[j], j);
    print(a);
    quickSort(a, lb, j - 1);
    quickSort(a, j + 1, ub);
}

int main(void) {
    int a[] = {25, 57, 48, 37, 12, 92, 86, 33};
    n = sizeof a / sizeof a[0];
    printf("Input:                ");
    print(a);
    quickSort(a, 0, n - 1);
    printf("Sorted:               ");
    print(a);
    printf("Comparisons in scans: %ld\n", comparisons);
    return 0;
}
