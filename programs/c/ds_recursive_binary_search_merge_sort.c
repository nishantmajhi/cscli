/* Course: CSC165 Discrete Structures
 * Unit 4.2: Recursive Algorithms (binary search, merge sort)
 * Binary search and merge sort written recursively, tracing the calls
 * so the divide-and-conquer structure is visible.
 * Build: gcc -Wall -Wextra -std=c11 ds_recursive_binary_search_merge_sort.c -o ds_recursive_binary_search_merge_sort
 * Run:   ./ds_recursive_binary_search_merge_sort        (no input)
 */
#include <stdio.h>

int binarySearch(const int a[], int lo, int hi, int x, int depth) {
    printf("%*ssearch a[%d..%d]\n", depth * 2, "", lo, hi);
    if (lo > hi) return -1;
    int mid = (lo + hi) / 2;
    if (a[mid] == x) return mid;
    if (x < a[mid]) return binarySearch(a, lo, mid - 1, x, depth + 1);
    return binarySearch(a, mid + 1, hi, x, depth + 1);
}

void merge(int a[], int lo, int mid, int hi) {
    int tmp[64], i = lo, j = mid + 1, k = 0;
    while (i <= mid && j <= hi) tmp[k++] = a[i] <= a[j] ? a[i++] : a[j++];
    while (i <= mid) tmp[k++] = a[i++];
    while (j <= hi) tmp[k++] = a[j++];
    for (k = 0; k <= hi - lo; k++) a[lo + k] = tmp[k];
}

void mergeSort(int a[], int lo, int hi, int depth) {
    printf("%*ssort [", depth * 2, "");
    for (int i = lo; i <= hi; i++) printf("%s%d", i > lo ? " " : "", a[i]);
    printf("]\n");
    if (lo >= hi) return;               /* a list of one element is sorted */
    int mid = (lo + hi) / 2;
    mergeSort(a, lo, mid, depth + 1);
    mergeSort(a, mid + 1, hi, depth + 1);
    merge(a, lo, mid, hi);
    printf("%*smerged [", depth * 2, "");
    for (int i = lo; i <= hi; i++) printf("%s%d", i > lo ? " " : "", a[i]);
    printf("]\n");
}

int main(void) {
    int sorted[] = {1, 2, 3, 5, 6, 7, 8, 10, 12, 13, 15, 16, 18, 19, 20, 22};
    printf("Binary search for 19:\n");
    printf("=> index %d\n\n", binarySearch(sorted, 0, 15, 19, 1));

    int a[] = {8, 2, 4, 6, 9, 7, 10, 1, 5, 3};
    printf("Merge sort:\n");
    mergeSort(a, 0, 9, 1);
    printf("Result: ");
    for (int i = 0; i < 10; i++) printf("%d ", a[i]);
    printf("\n");
    return 0;
}
