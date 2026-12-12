/* Course: CSC165 Discrete Structures
 * Unit 6.4: Network Flows - Flows, Maximal Flows and Minimal Cuts,
 * the Max Flow-Min Cut Theorem
 * Ford-Fulkerson with BFS augmenting paths (Edmonds-Karp), printing
 * each augmenting path, then the minimum cut found from the residual graph.
 * Build: gcc -Wall -Wextra -std=c11 ds_max_flow_min_cut.c -o ds_max_flow_min_cut
 * Run:   ./ds_max_flow_min_cut        (no input)
 */
#include <stdio.h>
#include <string.h>

#define N 6

int cap[N][N] = {          /* capacities: vertex 0 = source a, 5 = sink z */
    {0, 16, 13, 0, 0, 0},
    {0, 0, 10, 12, 0, 0},
    {0, 4, 0, 0, 14, 0},
    {0, 0, 9, 0, 0, 20},
    {0, 0, 0, 7, 0, 4},
    {0, 0, 0, 0, 0, 0},
};
const char *name = "abcdez";

int bfs(int res[N][N], int s, int t, int prev[]) {
    int seen[N] = {0}, queue[N], head = 0, tail = 0;
    seen[s] = 1; prev[s] = -1; queue[tail++] = s;
    while (head < tail) {
        int u = queue[head++];
        for (int v = 0; v < N; v++)
            if (!seen[v] && res[u][v] > 0) { seen[v] = 1; prev[v] = u; queue[tail++] = v; }
    }
    return seen[t];
}

int main(void) {
    int res[N][N], prev[N], s = 0, t = 5, flow = 0;
    memcpy(res, cap, sizeof res);
    while (bfs(res, s, t, prev)) {
        int bottleneck = 1 << 30;
        for (int v = t; v != s; v = prev[v])
            if (res[prev[v]][v] < bottleneck) bottleneck = res[prev[v]][v];
        int path[N], len = 0;
        for (int v = t; v != s; v = prev[v]) {
            res[prev[v]][v] -= bottleneck;    /* use forward capacity */
            res[v][prev[v]] += bottleneck;    /* allow undoing later */
            path[len++] = v;
        }
        printf("Augmenting path: a");
        while (len > 0) printf(" -> %c", name[path[--len]]);
        printf("  (+%d)\n", bottleneck);
        flow += bottleneck;
    }
    printf("Maximum flow = %d\n\nFinal flow on each edge:\n", flow);
    for (int u = 0; u < N; u++)
        for (int v = 0; v < N; v++)
            if (cap[u][v] > 0) printf("  %c->%c: %2d / %2d\n", name[u], name[v], cap[u][v] - res[u][v], cap[u][v]);

    /* Vertices reachable from s in the residual graph form side S of a minimum cut */
    int seenS[N] = {0}, queue[N], head = 0, tail = 0;
    seenS[s] = 1; queue[tail++] = s;
    while (head < tail) {
        int u = queue[head++];
        for (int v = 0; v < N; v++) if (!seenS[v] && res[u][v] > 0) { seenS[v] = 1; queue[tail++] = v; }
    }
    int cut = 0;
    printf("\nMinimum cut edges (S -> T):");
    for (int u = 0; u < N; u++)
        for (int v = 0; v < N; v++)
            if (seenS[u] && !seenS[v] && cap[u][v] > 0) { printf(" %c->%c(%d)", name[u], name[v], cap[u][v]); cut += cap[u][v]; }
    printf("\nCut capacity = %d = maximum flow (Max Flow-Min Cut Theorem)\n", cut);
    return 0;
}
