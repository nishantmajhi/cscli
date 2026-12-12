/* Course: CSC165 Discrete Structures
 * Unit 1.1: Sets - Subsets, Power Set, Cartesian Product
 * Lists every subset of a set (2^n of them, one per binary number) and
 * the Cartesian products A x B and A x B x C.
 * Build: gcc -Wall -Wextra -std=c11 ds_power_set_cartesian.c -o ds_power_set_cartesian
 * Run:   ./ds_power_set_cartesian        (no input)
 */
#include <stdio.h>

int main(void) {
    const char *S[] = {"a", "b", "c", "d"};
    int n = 4;

    printf("Power set of {a, b, c, d} (%d subsets):\n", 1 << n);
    for (int mask = 0; mask < (1 << n); mask++) {   /* each mask is one subset */
        printf("  {");
        int first = 1;
        for (int i = 0; i < n; i++)
            if (mask & (1 << i)) {
                printf(first ? "%s" : ", %s", S[i]);
                first = 0;
            }
        printf("}\n");
    }

    int A[] = {1, 2, 3};
    char B[] = {'x', 'y'};
    printf("\nA x B (|A|*|B| = %d pairs):\n  ", 3 * 2);
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 2; j++)
            printf("(%d,%c) ", A[i], B[j]);
    printf("\nB x A:\n  ");
    for (int j = 0; j < 2; j++)
        for (int i = 0; i < 3; i++)
            printf("(%c,%d) ", B[j], A[i]);
    printf("\n(A x B != B x A in general)\n");

    int C[] = {0, 1};
    printf("\nA x B x C (%d triples):\n  ", 3 * 2 * 2);
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 2; j++)
            for (int k = 0; k < 2; k++)
                printf("(%d,%c,%d) ", A[i], B[j], C[k]);
    printf("\n");
    return 0;
}
