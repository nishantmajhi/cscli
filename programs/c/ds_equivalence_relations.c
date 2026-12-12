/* Course: CSC165 Discrete Structures
 * Unit 6.1: Equivalence Relations, Equivalence Classes and Partitions
 * Checks that congruence modulo m is an equivalence relation, lists its
 * classes, and finds the partition induced by a relation given as pairs.
 * Build: gcc -Wall -Wextra -std=c11 ds_equivalence_relations.c -o ds_equivalence_relations
 * Run:   ./ds_equivalence_relations        (no input)
 */
#include <stdio.h>

#define N 12

int main(void) {
    int m = 4, R[N][N];
    for (int a = 0; a < N; a++)
        for (int b = 0; b < N; b++) R[a][b] = (a - b) % m == 0;   /* a = b (mod m) */

    int refl = 1, sym = 1, trans = 1;
    for (int a = 0; a < N; a++) {
        if (!R[a][a]) refl = 0;
        for (int b = 0; b < N; b++) {
            if (R[a][b] != R[b][a]) sym = 0;
            for (int c = 0; c < N; c++) if (R[a][b] && R[b][c] && !R[a][c]) trans = 0;
        }
    }
    printf("Congruence mod %d on {0..%d}: reflexive=%d symmetric=%d transitive=%d\n", m, N - 1, refl, sym, trans);

    int cls[N];
    for (int i = 0; i < N; i++) cls[i] = -1;
    int k = 0;
    for (int a = 0; a < N; a++) {
        if (cls[a] != -1) continue;
        printf("  [%d] = {", a);
        int first = 1;
        for (int b = 0; b < N; b++)
            if (R[a][b]) { cls[b] = k; printf(first ? "%d" : ", %d", b); first = 0; }
        printf("}\n");
        k++;
    }
    printf("  %d classes form a partition of the set\n\n", k);

    /* Partition from a relation given as pairs on {a..f} (already an equivalence) */
    const char *elems = "abcdef";
    int pairs[][2] = {{0, 0}, {1, 1}, {2, 2}, {3, 3}, {4, 4}, {5, 5},
                      {0, 2}, {2, 0}, {1, 4}, {4, 1}, {1, 5}, {5, 1}, {4, 5}, {5, 4}};
    int M[6][6] = {{0}};
    for (unsigned i = 0; i < sizeof pairs / sizeof pairs[0]; i++) M[pairs[i][0]][pairs[i][1]] = 1;
    int done[6] = {0};
    printf("Partition from R on {a,b,c,d,e,f}:");
    for (int a = 0; a < 6; a++) {
        if (done[a]) continue;
        printf(" {");
        for (int b = 0; b < 6; b++) if (M[a][b]) { printf("%c", elems[b]); done[b] = 1; }
        printf("}");
    }
    printf("\n");
    return 0;
}
