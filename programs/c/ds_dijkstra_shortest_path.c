/* Course: CSC165 Discrete Structures
 * Unit 6.2: Shortest Path Algorithm (Dijkstra's Algorithm)
 * Weighted graph as a cost matrix; Dijkstra's labelling procedure with
 * the label table printed at each iteration, then the shortest paths.
 * Build: gcc -Wall -Wextra -std=c11 ds_dijkstra_shortest_path.c -o ds_dijkstra_shortest_path
 * Run:   ./ds_dijkstra_shortest_path        (no input)
 */
#include <stdio.h>
#include <limits.h>

#define N 6
#define INF INT_MAX

void printPath(const int prev[], int v) {
    if (prev[v] >= 0) { printPath(prev, prev[v]); printf(" -> "); }
    printf("%c", "abcdez"[v]);
}

int main(void) {
    /* Rosen's example graph a..z with 6 vertices: a b c d e z */
    int w[N][N] = {
        {0, 4, 2, 0, 0, 0},
        {4, 0, 1, 5, 0, 0},
        {2, 1, 0, 8, 10, 0},
        {0, 5, 8, 0, 2, 6},
        {0, 0, 10, 2, 0, 3},
        {0, 0, 0, 6, 3, 0},
    };
    const char *name = "abcdez";
    int L[N], prev[N], inS[N] = {0};
    for (int v = 0; v < N; v++) { L[v] = INF; prev[v] = -1; }
    L[0] = 0;

    printf("Iter  chosen   labels: ");
    for (int v = 0; v < N; v++) printf("%5c", name[v]);
    printf("\n");
    for (int it = 1; it <= N; it++) {
        int u = -1;
        for (int v = 0; v < N; v++)          /* vertex not in S with minimum label */
            if (!inS[v] && L[v] != INF && (u < 0 || L[v] < L[u])) u = v;
        if (u < 0) break;
        inS[u] = 1;
        for (int v = 0; v < N; v++)          /* relax edges out of u */
            if (w[u][v] && !inS[v] && L[u] + w[u][v] < L[v]) {
                L[v] = L[u] + w[u][v];
                prev[v] = u;
            }
        printf("%4d    %c      %8s", it, name[u], "");
        for (int v = 0; v < N; v++) {
            if (L[v] == INF) printf("  inf");
            else printf("%5d", L[v]);
        }
        printf("\n");
    }
    printf("\nShortest paths from a:\n");
    for (int v = 1; v < N; v++) {
        printf("  to %c (length %2d): ", name[v], L[v]);
        printPath(prev, v);
        printf("\n");
    }
    return 0;
}
