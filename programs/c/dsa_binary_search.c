/* Course: CSC211 Data Structures and Algorithms
 * Unit 7.1-7.2: Binary Search and its Efficiency
 * Iterative and recursive binary search on a sorted array, with the
 * probes traced; at most floor(log2 n) + 1 comparisons: O(log n).
 * Also interpolation search for uniformly distributed keys.
 * Build: gcc -Wall -Wextra -std=c11 dsa_binary_search.c -o dsa_binary_search -lm
 * Run:   ./dsa_binary_search        (no input)
 */
#include <stdio.h>
#include <math.h>

int binaryIter(const int a[], int n, int key, int *probes) {
    int lo = 0, hi = n - 1;
    *probes = 0;
    while (lo <= hi) {
        int mid = lo + (hi - lo) / 2;     /* avoids overflow of lo + hi */
        (*probes)++;
        printf("    lo=%2d hi=%2d mid=%2d a[mid]=%d\n", lo, hi, mid, a[mid]);
        if (a[mid] == key) return mid;
        if (key < a[mid]) hi = mid - 1; else lo = mid + 1;
    }
    return -1;
}

int binaryRec(const int a[], int lo, int hi, int key) {
    if (lo > hi) return -1;
    int mid = lo + (hi - lo) / 2;
    if (a[mid] == key) return mid;
    return key < a[mid] ? binaryRec(a, lo, mid - 1, key) : binaryRec(a, mid + 1, hi, key);
}

int interpolation(const int a[], int n, int key, int *probes) {
    int lo = 0, hi = n - 1;
    *probes = 0;
    while (lo <= hi && key >= a[lo] && key <= a[hi]) {
        (*probes)++;
        if (a[hi] == a[lo]) return a[lo] == key ? lo : -1;
        int pos = lo + (int)((double)(key - a[lo]) * (hi - lo) / (a[hi] - a[lo]));   /* estimate */
        if (a[pos] == key) return pos;
        if (a[pos] < key) lo = pos + 1; else hi = pos - 1;
    }
    return -1;
}

int main(void) {
    int a[] = {3, 9, 14, 21, 28, 35, 42, 50, 57, 63, 70, 77, 84, 91, 98};
    int n = sizeof a / sizeof a[0], probes;
    int keys[] = {63, 4};
    for (int k = 0; k < 2; k++) {
        printf("Iterative search for %d:\n", keys[k]);
        int pos = binaryIter(a, n, keys[k], &probes);
        printf("  -> index %d after %d probes\n", pos, probes);
        printf("  recursive -> index %d\n", binaryRec(a, 0, n - 1, keys[k]));
    }
    printf("Worst case for n=%d: floor(log2 n)+1 = %d probes; n=1,000,000 needs only %d\n",
           n, (int)floor(log2(n)) + 1, (int)floor(log2(1000000)) + 1);

    int pos = interpolation(a, n, 63, &probes);
    printf("Interpolation search for 63 -> index %d after %d probe(s)\n", pos, probes);
    return 0;
}
