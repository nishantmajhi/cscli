/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.2: Comparison Sorting - Selection Sort
 * Each pass selects the minimum of the unsorted part and swaps it to
 * the front. Always n(n-1)/2 comparisons, at most n-1 swaps; O(n^2),
 * not stable, in place.
 * Build: gcc -Wall -Wextra -std=c11 dsa_selection_sort.c -o dsa_selection_sort
 * Run:   ./dsa_selection_sort        (no input)
 */
#include <stdio.h>

void print(const char *label, const int a[], int n) {
    printf("%-10s", label);
    for (int i = 0; i < n; i++) printf("%3d", a[i]);
    printf("\n");
}

int main(void) {
    int a[] = {25, 57, 48, 37, 12, 92, 86, 33};
    int n = sizeof a / sizeof a[0], comparisons = 0, swaps = 0;
    print("Input:", a, n);
    for (int i = 0; i < n - 1; i++) {
        int min = i;
        for (int j = i + 1; j < n; j++) {
            comparisons++;
            if (a[j] < a[min]) min = j;
        }
        if (min != i) { int t = a[i]; a[i] = a[min]; a[min] = t; swaps++; }
        char label[32];
        snprintf(label, sizeof label, "Pass %d:", i + 1);
        print(label, a, n);
    }
    printf("Comparisons = %d (n(n-1)/2 = %d), swaps = %d\n", comparisons, n * (n - 1) / 2, swaps);
    return 0;
}
