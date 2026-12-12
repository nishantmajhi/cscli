/* Course: CSC165 Discrete Structures
 * Unit 5.1: Generating Permutations and Combinations
 * Lexicographic next-permutation algorithm, next r-combination of
 * {1..n}, and generating all subsets as bit strings.
 * Build: gcc -Wall -Wextra -std=c11 ds_generate_permutations_combinations.c -o ds_generate_permutations_combinations
 * Run:   ./ds_generate_permutations_combinations        (no input)
 */
#include <stdio.h>

/* Rosen's algorithm: returns 0 when a is the last permutation */
int nextPermutation(int a[], int n) {
    int j = n - 2;
    while (j >= 0 && a[j] > a[j + 1]) j--;    /* largest j with a[j] < a[j+1] */
    if (j < 0) return 0;
    int k = n - 1;
    while (a[j] > a[k]) k--;                  /* smallest a[k] > a[j] to the right */
    int t = a[j]; a[j] = a[k]; a[k] = t;
    for (int r = j + 1, s = n - 1; r < s; r++, s--) {   /* reverse the tail */
        t = a[r]; a[r] = a[s]; a[s] = t;
    }
    return 1;
}

/* Next r-combination of {1..n} in lexicographic order */
int nextCombination(int a[], int r, int n) {
    int i = r - 1;
    while (i >= 0 && a[i] == n - r + i + 1) i--;
    if (i < 0) return 0;
    a[i]++;
    for (int j = i + 1; j < r; j++) a[j] = a[i] + j - i;
    return 1;
}

int main(void) {
    int p[] = {1, 2, 3, 4}, count = 0;
    printf("Permutations of {1,2,3,4} in lexicographic order:\n");
    do {
        printf("  %d%d%d%d", p[0], p[1], p[2], p[3]);
        if (++count % 6 == 0) printf("\n");
    } while (nextPermutation(p, 4));
    printf("Total: %d\n\n", count);

    int c[] = {1, 2, 3};
    count = 0;
    printf("3-combinations of {1,2,3,4,5}:\n");
    do {
        printf("  {%d,%d,%d}", c[0], c[1], c[2]);
        count++;
    } while (nextCombination(c, 3, 5));
    printf("\nTotal: %d\n\n", count);

    printf("Subsets of {a,b,c} as bit strings:\n");
    for (int m = 0; m < 8; m++) {
        printf("  %d%d%d -> {", (m >> 2) & 1, (m >> 1) & 1, m & 1);
        int first = 1;
        for (int i = 0; i < 3; i++)
            if (m & (4 >> i)) { printf(first ? "%c" : ",%c", 'a' + i); first = 0; }
        printf("}\n");
    }
    return 0;
}
