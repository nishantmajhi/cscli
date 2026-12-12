/* Course: CSC165 Discrete Structures
 * Unit 5.2: Randomized Algorithms
 * A Las Vegas algorithm (randomized quicksort: always correct, random
 * running time) and a Monte Carlo algorithm (estimating pi; and
 * Freivalds' check of a matrix product with one-sided error).
 * Build: gcc -Wall -Wextra -std=c11 ds_randomized_algorithms.c -o ds_randomized_algorithms
 * Run:   ./ds_randomized_algorithms        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

long comparisons;

void swap(int *a, int *b) { int t = *a; *a = *b; *b = t; }

void randomizedQuicksort(int a[], int lo, int hi) {
    if (lo >= hi) return;
    int r = lo + rand() % (hi - lo + 1);   /* random pivot avoids worst-case inputs */
    swap(&a[r], &a[hi]);
    int pivot = a[hi], i = lo;
    for (int j = lo; j < hi; j++) {
        comparisons++;
        if (a[j] < pivot) swap(&a[i++], &a[j]);
    }
    swap(&a[i], &a[hi]);
    randomizedQuicksort(a, lo, i - 1);
    randomizedQuicksort(a, i + 1, hi);
}

#define N 3
/* Freivalds: is A*B == C? Pick random 0/1 vector r and compare A(Br) with Cr */
int freivalds(int A[N][N], int B[N][N], int Cm[N][N], int rounds) {
    for (int t = 0; t < rounds; t++) {
        int r[N], Br[N] = {0}, ABr[N] = {0}, Cr[N] = {0};
        for (int i = 0; i < N; i++) r[i] = rand() % 2;
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++) { Br[i] += B[i][j] * r[j]; Cr[i] += Cm[i][j] * r[j]; }
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++) ABr[i] += A[i][j] * Br[j];
        for (int i = 0; i < N; i++)
            if (ABr[i] != Cr[i]) return 0;     /* definitely wrong */
    }
    return 1;                                  /* correct with probability >= 1 - 2^-rounds */
}

int main(void) {
    srand(123);
    int n = 1000, a[1000];
    for (int i = 0; i < n; i++) a[i] = i;      /* sorted input: bad for a fixed pivot */
    randomizedQuicksort(a, 0, n - 1);
    int ok = 1;
    for (int i = 1; i < n; i++) if (a[i - 1] > a[i]) ok = 0;
    printf("Randomized quicksort on sorted 1000 items: %s, %ld comparisons "
           "(fixed last-element pivot would need %d)\n", ok ? "sorted" : "ERROR",
           comparisons, n * (n - 1) / 2);

    int inside = 0, samples = 1000000;
    for (int i = 0; i < samples; i++) {
        double x = (double)rand() / RAND_MAX, y = (double)rand() / RAND_MAX;
        if (x * x + y * y <= 1) inside++;
    }
    printf("Monte Carlo estimate of pi with %d points: %.4f\n", samples, 4.0 * inside / samples);

    int A[N][N] = {{2, 3, 1}, {4, 0, 5}, {1, 2, 3}};
    int B[N][N] = {{1, 0, 2}, {3, 1, 0}, {2, 4, 1}};
    int good[N][N] = {{13, 7, 5}, {14, 20, 13}, {13, 14, 5}};
    int bad[N][N] = {{13, 7, 5}, {14, 20, 13}, {13, 14, 6}};
    printf("Freivalds check (10 rounds): correct product -> %s, wrong product -> %s\n",
           freivalds(A, B, good, 10) ? "accepted" : "rejected",
           freivalds(A, B, bad, 10) ? "accepted" : "rejected");
    return 0;
}
