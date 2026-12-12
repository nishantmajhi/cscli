/* Course: CSC165 Discrete Structures
 * Unit 6.1: Closure of Relations - Warshall's Algorithm
 * Computes the transitive closure in O(n^3) by building W0 = M_R,
 * W1, ..., Wn where Wk allows interior vertices from {v1..vk}.
 * Build: gcc -Wall -Wextra -std=c11 ds_warshall_algorithm.c -o ds_warshall_algorithm
 * Run:   ./ds_warshall_algorithm        (no input)
 */
#include <stdio.h>

#define N 4

void print(int k, int W[N][N]) {
    printf("W%d:\n", k);
    for (int i = 0; i < N; i++) {
        printf("  ");
        for (int j = 0; j < N; j++) printf("%d ", W[i][j]);
        printf("\n");
    }
}

int main(void) {
    /* Relation from Rosen: a->d, b->a, b->c, c->a, c->d, d->c */
    int W[N][N] = {{0, 0, 0, 1}, {1, 0, 1, 0}, {1, 0, 0, 1}, {0, 0, 1, 0}};
    print(0, W);
    for (int k = 0; k < N; k++) {
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++)
                /* path i->j exists if it already did, or via vertex k */
                W[i][j] = W[i][j] || (W[i][k] && W[k][j]);
        print(k + 1, W);
    }
    printf("W4 is the transitive closure (vertices a,b,c,d = rows 1..4).\n");
    return 0;
}
