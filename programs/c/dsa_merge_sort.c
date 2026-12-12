/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.3: Divide and Conquer Sorting - Merge Sort
 * Split in half, sort each half recursively, merge the two sorted
 * halves using a temporary array. O(n log n) in all cases, stable,
 * needs O(n) extra space. A bottom-up (iterative) version is included.
 * Build: gcc -Wall -Wextra -std=c11 dsa_merge_sort.c -o dsa_merge_sort
 * Run:   ./dsa_merge_sort        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void merge(int a[], int tmp[], int lo, int mid, int hi) {
    int i = lo, j = mid + 1, k = lo;
    while (i <= mid && j <= hi) tmp[k++] = (a[i] <= a[j]) ? a[i++] : a[j++];  /* <= keeps it stable */
    while (i <= mid) tmp[k++] = a[i++];
    while (j <= hi) tmp[k++] = a[j++];
    memcpy(a + lo, tmp + lo, (size_t)(hi - lo + 1) * sizeof(int));
}

void mergeSort(int a[], int tmp[], int lo, int hi) {
    if (lo >= hi) return;
    int mid = lo + (hi - lo) / 2;
    mergeSort(a, tmp, lo, mid);
    mergeSort(a, tmp, mid + 1, hi);
    merge(a, tmp, lo, mid, hi);
    printf("  merged a[%d..%d]: ", lo, hi);
    for (int i = lo; i <= hi; i++) printf("%d ", a[i]);
    printf("\n");
}

void mergeSortBottomUp(int a[], int n) {
    int *tmp = malloc(n * sizeof *tmp);
    for (int width = 1; width < n; width *= 2)          /* merge runs of size width */
        for (int lo = 0; lo < n - width; lo += 2 * width) {
            int hi = lo + 2 * width - 1;
            if (hi >= n) hi = n - 1;
            merge(a, tmp, lo, lo + width - 1, hi);
        }
    free(tmp);
}

int main(void) {
    int a[] = {38, 27, 43, 3, 9, 82, 10, 55};
    int n = sizeof a / sizeof a[0];
    int *tmp = malloc(n * sizeof *tmp);
    printf("Input : ");
    for (int i = 0; i < n; i++) printf("%d ", a[i]);
    printf("\nRecursive merge sort:\n");
    mergeSort(a, tmp, 0, n - 1);
    free(tmp);

    int b[] = {5, 1, 4, 2, 8, 0, 2, 9, 7};
    mergeSortBottomUp(b, 9);
    printf("Bottom-up merge sort of 5 1 4 2 8 0 2 9 7: ");
    for (int i = 0; i < 9; i++) printf("%d ", b[i]);
    printf("\n");
    return 0;
}
