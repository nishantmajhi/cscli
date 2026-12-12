/* Course: CSC211 Data Structures and Algorithms
 * Unit 7.1-7.2: Sequential Search and its Efficiency
 * Plain linear search, sentinel search (one comparison fewer per step),
 * and search in a sorted array that stops early; counts comparisons.
 * Average successful search ~ n/2 comparisons, unsuccessful n: O(n).
 * Build: gcc -Wall -Wextra -std=c11 dsa_sequential_search.c -o dsa_sequential_search
 * Run:   ./dsa_sequential_search        (no input)
 */
#include <stdio.h>

int cmps;

int linearSearch(const int a[], int n, int key) {
    for (int i = 0; i < n; i++) { cmps++; if (a[i] == key) return i; }
    return -1;
}

int sentinelSearch(int a[], int n, int key) {   /* a must have room for a[n] */
    a[n] = key;                                   /* key is guaranteed to be found */
    int i = 0;
    while (a[i] != key) { cmps++; i++; }
    cmps++;
    return i < n ? i : -1;
}

int sortedSearch(const int a[], int n, int key) {
    for (int i = 0; i < n; i++) {
        cmps++;
        if (a[i] == key) return i;
        if (a[i] > key) break;                    /* passed where it would be */
    }
    return -1;
}

int main(void) {
    int a[11] = {42, 17, 8, 99, 23, 4, 16, 15, 61, 30};
    int s[] = {4, 8, 15, 16, 17, 23, 30, 42, 61, 99};
    int n = 10, keys[] = {23, 50};
    for (int k = 0; k < 2; k++) {
        int key = keys[k], pos;
        cmps = 0; pos = linearSearch(a, n, key);
        printf("key %d: linear   -> %2d (%d comparisons)\n", key, pos, cmps);
        cmps = 0; pos = sentinelSearch(a, n, key);
        printf("key %d: sentinel -> %2d (%d comparisons, no index test)\n", key, pos, cmps);
        cmps = 0; pos = sortedSearch(s, n, key);
        printf("key %d: sorted   -> %2d (%d comparisons, early exit)\n", key, pos, cmps);
    }
    long total = 0;
    for (int i = 0; i < n; i++) { cmps = 0; linearSearch(a, n, a[i]); total += cmps; }
    printf("Average comparisons over all successful searches: %.1f ((n+1)/2 = %.1f)\n",
           (double)total / n, (n + 1) / 2.0);
    return 0;
}
