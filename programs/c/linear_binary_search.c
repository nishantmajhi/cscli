/* Course: CSC115 C Programming
 * Unit 6: Arrays - array manipulation
 * Searching an array: linear search on unsorted data and binary search
 * on sorted data, counting comparisons.
 * Build: gcc -Wall -Wextra -std=c11 linear_binary_search.c -o linear_binary_search
 * Run:   ./linear_binary_search        (no input)
 */
#include <stdio.h>

int linearSearch(const int a[], int n, int key, int *comparisons) {
    *comparisons = 0;
    for (int i = 0; i < n; i++) {
        (*comparisons)++;
        if (a[i] == key) return i;
    }
    return -1;
}

int binarySearch(const int a[], int n, int key, int *comparisons) {
    int low = 0, high = n - 1;
    *comparisons = 0;
    while (low <= high) {
        int mid = (low + high) / 2;
        (*comparisons)++;
        if (a[mid] == key) return mid;
        if (key < a[mid]) high = mid - 1;   /* search left half */
        else low = mid + 1;                 /* search right half */
    }
    return -1;
}

int main(void) {
    int unsorted[] = {42, 7, 19, 73, 4, 88, 23, 56};
    int sorted[] = {4, 7, 19, 23, 42, 56, 73, 88};
    int n = 8, cmp, keys[] = {73, 5};

    for (int k = 0; k < 2; k++) {
        int pos = linearSearch(unsorted, n, keys[k], &cmp);
        printf("Linear search %d: %s index %d (%d comparisons)\n", keys[k],
               pos >= 0 ? "found at" : "not found,", pos, cmp);
        pos = binarySearch(sorted, n, keys[k], &cmp);
        printf("Binary search %d: %s index %d (%d comparisons)\n", keys[k],
               pos >= 0 ? "found at" : "not found,", pos, cmp);
    }
    return 0;
}
