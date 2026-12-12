/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.4: Efficiency of Sorting Algorithms
 * Counts comparisons and measures time of bubble, selection, insertion,
 * shell, merge, quick and heap sort on random, sorted and reversed data.
 * Build: gcc -Wall -Wextra -std=c11 -O2 dsa_sorting_efficiency.c -o dsa_sorting_efficiency
 * Run:   ./dsa_sorting_efficiency        (no input; takes a second or two)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static long cmps;
static int less(int x, int y) { cmps++; return x < y; }
static void swap(int *x, int *y) { int t = *x; *x = *y; *y = t; }

void bubble(int a[], int n) {
    for (int i = 0; i < n - 1; i++) {
        int s = 0;
        for (int j = 0; j < n - 1 - i; j++) if (less(a[j + 1], a[j])) { swap(&a[j], &a[j + 1]); s = 1; }
        if (!s) break;
    }
}
void selection(int a[], int n) {
    for (int i = 0; i < n - 1; i++) {
        int m = i;
        for (int j = i + 1; j < n; j++) if (less(a[j], a[m])) m = j;
        swap(&a[i], &a[m]);
    }
}
void insertion(int a[], int n) {
    for (int i = 1; i < n; i++) {
        int k = a[i], j = i - 1;
        while (j >= 0 && less(k, a[j])) { a[j + 1] = a[j]; j--; }
        a[j + 1] = k;
    }
}
void shell(int a[], int n) {
    for (int g = n / 2; g > 0; g /= 2)
        for (int i = g; i < n; i++) {
            int k = a[i], j = i;
            while (j >= g && less(k, a[j - g])) { a[j] = a[j - g]; j -= g; }
            a[j] = k;
        }
}
static int *tmpBuf;
void msort(int a[], int lo, int hi) {
    if (lo >= hi) return;
    int mid = (lo + hi) / 2, i = lo, j = mid + 1, k = lo;
    msort(a, lo, mid);
    msort(a, mid + 1, hi);
    while (i <= mid && j <= hi) tmpBuf[k++] = less(a[j], a[i]) ? a[j++] : a[i++];
    while (i <= mid) tmpBuf[k++] = a[i++];
    while (j <= hi) tmpBuf[k++] = a[j++];
    memcpy(a + lo, tmpBuf + lo, (size_t)(hi - lo + 1) * sizeof(int));
}
void merge(int a[], int n) { tmpBuf = malloc(n * sizeof(int)); msort(a, 0, n - 1); free(tmpBuf); }
void qsortRec(int a[], int lo, int hi) {
    while (lo < hi) {
        swap(&a[lo], &a[(lo + hi) / 2]);          /* middle element as pivot */
        int p = a[lo], i = lo;
        for (int j = lo + 1; j <= hi; j++) if (less(a[j], p)) swap(&a[++i], &a[j]);
        swap(&a[lo], &a[i]);
        if (i - lo < hi - i) { qsortRec(a, lo, i - 1); lo = i + 1; }   /* recurse on smaller part */
        else { qsortRec(a, i + 1, hi); hi = i - 1; }
    }
}
void quick(int a[], int n) { qsortRec(a, 0, n - 1); }
void sift(int a[], int n, int i) {
    while (2 * i + 1 < n) {
        int c = 2 * i + 1;
        if (c + 1 < n && less(a[c], a[c + 1])) c++;
        if (!less(a[i], a[c])) break;
        swap(&a[i], &a[c]);
        i = c;
    }
}
void heap(int a[], int n) {
    for (int i = n / 2 - 1; i >= 0; i--) sift(a, n, i);
    for (int e = n - 1; e > 0; e--) { swap(&a[0], &a[e]); sift(a, e, 0); }
}

int main(void) {
    const char *names[] = {"Bubble", "Selection", "Insertion", "Shell", "Merge", "Quick", "Heap"};
    void (*sorts[])(int[], int) = {bubble, selection, insertion, shell, merge, quick, heap};
    const char *kinds[] = {"random", "sorted", "reversed"};
    int n = 5000;
    int *base = malloc(n * sizeof(int)), *a = malloc(n * sizeof(int));
    srand(1);
    printf("n = %d; comparisons (time in ms)\n%-10s", n, "");
    for (int k = 0; k < 3; k++) printf("%22s", kinds[k]);
    printf("\n");
    for (int s = 0; s < 7; s++) {
        printf("%-10s", names[s]);
        for (int k = 0; k < 3; k++) {
            for (int i = 0; i < n; i++) base[i] = k == 0 ? rand() % 100000 : k == 1 ? i : n - i;
            memcpy(a, base, n * sizeof(int));
            cmps = 0;
            clock_t t0 = clock();
            sorts[s](a, n);
            double ms = 1000.0 * (clock() - t0) / CLOCKS_PER_SEC;
            for (int i = 1; i < n; i++) if (a[i - 1] > a[i]) { printf(" NOT SORTED"); break; }
            printf("%14ld (%5.1f)", cmps, ms);
        }
        printf("\n");
    }
    free(base);
    free(a);
    return 0;
}
