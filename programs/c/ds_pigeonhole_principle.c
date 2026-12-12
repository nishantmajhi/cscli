/* Course: CSC165 Discrete Structures
 * Unit 5.1: Pigeonhole Principle (basic and generalized)
 * Demonstrations: among n+1 numbers two share a remainder mod n;
 * birthday-month collisions; ceil(N/k) bound; and the subset-sum
 * pigeonhole (some consecutive block of n numbers sums to a multiple of n).
 * Build: gcc -Wall -Wextra -std=c11 ds_pigeonhole_principle.c -o ds_pigeonhole_principle
 * Run:   ./ds_pigeonhole_principle        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    srand(7);
    /* 1. Any n+1 integers contain two with the same remainder mod n */
    int n = 10, nums[11], seen[10];
    for (int i = 0; i < 10; i++) seen[i] = -1;
    printf("11 random numbers:");
    for (int i = 0; i <= n; i++) { nums[i] = rand() % 1000; printf(" %d", nums[i]); }
    printf("\n");
    for (int i = 0; i <= n; i++) {
        int r = nums[i] % n;
        if (seen[r] >= 0) {
            printf("  %d and %d have the same remainder %d mod %d (difference divisible by %d)\n",
                   nums[seen[r]], nums[i], r, n, n);
            break;
        }
        seen[r] = i;
    }

    /* 2. Generalized: N objects in k boxes -> some box has >= ceil(N/k) */
    int N = 100, k = 12, box[12] = {0};
    for (int i = 0; i < N; i++) box[rand() % k]++;
    int max = 0;
    for (int i = 0; i < k; i++) if (box[i] > max) max = box[i];
    printf("\n%d people, %d birth months: guaranteed some month has >= ceil(%d/%d) = %d;"
           " in this sample the max is %d\n", N, k, N, k, (N + k - 1) / k, max);

    printf("Minimum students to guarantee 6 with the same grade (5 grades): %d\n", 5 * (6 - 1) + 1);

    /* 3. Among any n integers, some consecutive block sums to a multiple of n:
     *    the n prefix sums (plus 0) give n+1 values in n remainder boxes. */
    int a[] = {3, 5, 2, 6, 4, 1, 9};
    int m = 7, first[7], prefix = 0;
    for (int i = 0; i < m; i++) first[i] = -2;
    first[0] = -1;                                 /* empty prefix has sum 0 */
    for (int i = 0; i < m; i++) {
        prefix += a[i];
        int r = prefix % m;
        if (first[r] != -2) {
            int s = 0;
            printf("\nBlock a[%d..%d] = ", first[r] + 1, i);
            for (int j = first[r] + 1; j <= i; j++) { printf("%d ", a[j]); s += a[j]; }
            printf("sums to %d, a multiple of %d\n", s, m);
            break;
        }
        first[r] = i;
    }
    return 0;
}
