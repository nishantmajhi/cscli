/* Course: CSC165 Discrete Structures
 * Unit 6.2: Connectivity in Graphs - paths, connected components,
 * counting paths with powers of the adjacency matrix, cut vertices
 * Build: gcc -Wall -Wextra -std=c11 ds_graph_connectivity.c -o ds_graph_connectivity
 * Run:   ./ds_graph_connectivity        (no input)
 */
#include <stdio.h>
#include <string.h>

#define N 7

int G[N][N];

void dfs(int u, int comp[], int c, int skip) {
    comp[u] = c;
    for (int v = 0; v < N; v++)
        if (G[u][v] && comp[v] == -1 && v != skip) dfs(v, comp, c, skip);
}

int countComponents(int skip) {
    int comp[N], c = 0;
    for (int i = 0; i < N; i++) comp[i] = -1;
    for (int i = 0; i < N; i++)
        if (i != skip && comp[i] == -1) dfs(i, comp, c++, skip);
    return c;
}

int main(void) {
    int edges[][2] = {{0, 1}, {1, 2}, {0, 2}, {2, 3}, {4, 5}, {5, 6}};
    for (unsigned k = 0; k < sizeof edges / sizeof edges[0]; k++)
        G[edges[k][0]][edges[k][1]] = G[edges[k][1]][edges[k][0]] = 1;

    int comp[N];
    for (int i = 0; i < N; i++) comp[i] = -1;
    int c = 0;
    for (int i = 0; i < N; i++) if (comp[i] == -1) dfs(i, comp, c++, -1);
    printf("Connected components: %d\n", c);
    for (int k = 0; k < c; k++) {
        printf("  component %d:", k + 1);
        for (int i = 0; i < N; i++) if (comp[i] == k) printf(" v%d", i);
        printf("\n");
    }
    printf("Graph is %sconnected\n", c == 1 ? "" : "not ");

    /* Cut vertices: removing them increases the number of components */
    printf("Cut vertices:");
    for (int v = 0; v < N; v++) if (countComponents(v) > c) printf(" v%d", v);
    printf("\n");

    /* Number of paths of length r between i and j = (A^r)[i][j] */
    long A[4][4] = {{0, 1, 1, 0}, {1, 0, 0, 1}, {1, 0, 0, 1}, {0, 1, 1, 0}};   /* a 4-cycle */
    long P[4][4], T[4][4];
    memcpy(P, A, sizeof P);
    for (int r = 2; r <= 4; r++) {
        for (int i = 0; i < 4; i++)
            for (int j = 0; j < 4; j++) {
                T[i][j] = 0;
                for (int k = 0; k < 4; k++) T[i][j] += P[i][k] * A[k][j];
            }
        memcpy(P, T, sizeof P);
        printf("Paths of length %d from a to d in the 4-cycle a-b-d-c-a: %ld\n", r, P[0][3]);
    }
    return 0;
}
