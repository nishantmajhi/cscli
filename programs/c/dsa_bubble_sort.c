/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.2: Comparison Sorting - Bubble Sort
 * Adjacent out-of-order pairs are swapped; after pass i the i largest
 * items are in place. Stops early when a pass makes no swap.
 * Best O(n), average/worst O(n^2), stable, in place.
 * Build: gcc -Wall -Wextra -std=c11 dsa_bubble_sort.c -o dsa_bubble_sort
 * Run:   ./dsa_bubble_sort        (no input)
 */
#include <stdio.h>

void print(const char *label, const int a[], int n) {
    printf("%-10s", label);
    for (int i = 0; i < n; i++) printf("%3d", a[i]);
    printf("\n");
}

void bubbleSort(int a[], int n) {
    int comparisons = 0, swaps = 0;
    for (int pass = 1; pass < n; pass++) {
        int swapped = 0;
        for (int j = 0; j < n - pass; j++) {
            comparisons++;
            if (a[j] > a[j + 1]) {
                int t = a[j]; a[j] = a[j + 1]; a[j + 1] = t;
                swapped = 1;
                swaps++;
            }
        }
        char label[32];
        snprintf(label, sizeof label, "Pass %d:", pass);
        print(label, a, n);
        if (!swapped) break;              /* already sorted */
    }
    printf("Comparisons = %d, swaps = %d\n", comparisons, swaps);
}

int main(void) {
    int a[] = {25, 57, 48, 37, 12, 92, 86, 33};
    int n = sizeof a / sizeof a[0];
    print("Input:", a, n);
    bubbleSort(a, n);
    print("Sorted:", a, n);
    return 0;
}
