/* Course: CSC165 Discrete Structures
 * Unit 6.2: Graph Isomorphism
 * Checks invariants (vertex/edge counts, degree sequence), then tries
 * every bijection of vertices (n! permutations) to find an isomorphism.
 * Build: gcc -Wall -Wextra -std=c11 ds_graph_isomorphism.c -o ds_graph_isomorphism
 * Run:   ./ds_graph_isomorphism        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

#define N 5

int found, perm[N], used[N];

int cmp(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }

int sameInvariants(int G[N][N], int H[N][N]) {
    int dg[N] = {0}, dh[N] = {0};
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) { dg[i] += G[i][j]; dh[i] += H[i][j]; }
    qsort(dg, N, sizeof(int), cmp);
    qsort(dh, N, sizeof(int), cmp);
    for (int i = 0; i < N; i++) if (dg[i] != dh[i]) return 0;   /* also implies same |E| */
    return 1;
}

void search(int G[N][N], int H[N][N], int k) {
    if (found) return;
    if (k == N) {
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++)
                if (G[i][j] != H[perm[i]][perm[j]]) return;   /* adjacency not preserved */
        found = 1;
        printf("  isomorphism f:");
        for (int i = 0; i < N; i++) printf(" u%d->v%d", i + 1, perm[i] + 1);
        printf("\n");
        return;
    }
    for (int v = 0; v < N; v++)
        if (!used[v]) {
            used[v] = 1; perm[k] = v;
            search(G, H, k + 1);
            used[v] = 0;
        }
}

void test(const char *title, int G[N][N], int H[N][N]) {
    printf("%s\n", title);
    if (!sameInvariants(G, H)) { printf("  degree sequences differ: not isomorphic\n"); return; }
    found = 0;
    search(G, H, 0);
    if (!found) printf("  same degrees, but no bijection preserves edges: not isomorphic\n");
}

int main(void) {
    /* G: 5-cycle u1-u2-u3-u4-u5-u1 ; H: 5-cycle in a different order */
    int G[N][N] = {{0, 1, 0, 0, 1}, {1, 0, 1, 0, 0}, {0, 1, 0, 1, 0}, {0, 0, 1, 0, 1}, {1, 0, 0, 1, 0}};
    int H[N][N] = {{0, 0, 1, 1, 0}, {0, 0, 0, 1, 1}, {1, 0, 0, 0, 1}, {1, 1, 0, 0, 0}, {0, 1, 1, 0, 0}};
    /* K: a triangle with a tail: different degree sequence */
    int K[N][N] = {{0, 1, 1, 0, 0}, {1, 0, 1, 0, 0}, {1, 1, 0, 1, 0}, {0, 0, 1, 0, 1}, {0, 0, 0, 1, 0}};
    /* P and Q: degree sequence (3,2,1,1,1), drawn differently */
    int P[N][N] = {{0, 1, 1, 1, 0}, {1, 0, 0, 0, 1}, {1, 0, 0, 0, 0}, {1, 0, 0, 0, 0}, {0, 1, 0, 0, 0}};
    int Q[N][N] = {{0, 1, 1, 1, 0}, {1, 0, 0, 0, 0}, {1, 0, 0, 0, 0}, {1, 0, 0, 0, 1}, {0, 0, 0, 1, 0}};
    /* Path P5 and triangle + separate edge: both have degrees (2,2,2,1,1) */
    int P5[N][N] = {{0, 1, 0, 0, 0}, {1, 0, 1, 0, 0}, {0, 1, 0, 1, 0}, {0, 0, 1, 0, 1}, {0, 0, 0, 1, 0}};
    int TE[N][N] = {{0, 1, 1, 0, 0}, {1, 0, 1, 0, 0}, {1, 1, 0, 0, 0}, {0, 0, 0, 0, 1}, {0, 0, 0, 1, 0}};
    test("G (5-cycle) vs H:", G, H);
    test("G vs K:", G, K);
    test("P vs Q:", P, Q);
    test("Path P5 vs triangle + edge:", P5, TE);
    return 0;
}
