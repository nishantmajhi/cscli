/* Course: CSC211 Data Structures and Algorithms
 * Unit 6: Sorting - Radix Sort (a non-comparison sort)
 * Sorts by the least significant digit first, using a stable counting
 * pass per digit (queues/buckets 0-9). O(d * (n + 10)) for d digits.
 * Build: gcc -Wall -Wextra -std=c11 dsa_radix_sort.c -o dsa_radix_sort
 * Run:   ./dsa_radix_sort        (no input)
 */
#include <stdio.h>

void print(const char *label, const int a[], int n) {
    printf("%-14s", label);
    for (int i = 0; i < n; i++) printf("%5d", a[i]);
    printf("\n");
}

int main(void) {
    int a[] = {170, 45, 75, 90, 802, 24, 2, 66, 315, 7};
    int n = sizeof a / sizeof a[0], out[10];
    print("Input:", a, n);
    int max = a[0];
    for (int i = 1; i < n; i++) if (a[i] > max) max = a[i];

    for (int exp = 1; max / exp > 0; exp *= 10) {
        int count[10] = {0};
        for (int i = 0; i < n; i++) count[(a[i] / exp) % 10]++;
        for (int d = 1; d < 10; d++) count[d] += count[d - 1];       /* end positions */
        for (int i = n - 1; i >= 0; i--) out[--count[(a[i] / exp) % 10]] = a[i];   /* stable */
        for (int i = 0; i < n; i++) a[i] = out[i];
        char label[24];
        snprintf(label, sizeof label, "by %d's digit:", exp);
        print(label, a, n);
    }
    print("Sorted:", a, n);
    return 0;
}
