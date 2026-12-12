/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.2: Comparison Sorting - Shell Sort
 * Insertion sort on elements gap apart, with shrinking gaps
 * (n/2, n/4, ..., 1). Large early moves make the final gap-1 pass fast.
 * Roughly O(n^1.5) with this gap sequence; not stable.
 * Build: gcc -Wall -Wextra -std=c11 dsa_shell_sort.c -o dsa_shell_sort
 * Run:   ./dsa_shell_sort        (no input)
 */
#include <stdio.h>

void print(const char *label, const int a[], int n) {
    printf("%-10s", label);
    for (int i = 0; i < n; i++) printf("%3d", a[i]);
    printf("\n");
}

int main(void) {
    int a[] = {35, 33, 42, 10, 14, 19, 27, 44, 26, 31, 8, 50};
    int n = sizeof a / sizeof a[0];
    print("Input:", a, n);
    for (int gap = n / 2; gap > 0; gap /= 2) {
        for (int i = gap; i < n; i++) {           /* gapped insertion sort */
            int key = a[i], j = i;
            while (j >= gap && a[j - gap] > key) {
                a[j] = a[j - gap];
                j -= gap;
            }
            a[j] = key;
        }
        char label[32];
        snprintf(label, sizeof label, "gap %d:", gap);
        print(label, a, n);
    }
    print("Sorted:", a, n);
    return 0;
}
