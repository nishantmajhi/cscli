/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - Link state routing (Dijkstra, as in OSPF)
 * Every router knows the whole topology (from flooded link-state packets)
 * and runs Dijkstra's shortest path algorithm from itself. Prints each step,
 * the final shortest paths and the forwarding table.
 * Build: gcc -Wall -Wextra -std=c11 cn_link_state_routing.c -o cn_link_state_routing
 * Run:   ./cn_link_state_routing [source-letter]   (default A)
 */
#include <stdio.h>

#define N 6
#define INF 9999

static const char name[N] = {'A', 'B', 'C', 'D', 'E', 'F'};
static const int cost[N][N] = {
    {0, 2, 5, 1, INF, INF},
    {2, 0, 3, 2, INF, INF},
    {5, 3, 0, 3, 1, 5},
    {1, 2, 3, 0, 1, INF},
    {INF, INF, 1, 1, 0, 2},
    {INF, INF, 5, INF, 2, 0}};

int main(int argc, char *argv[]) {
    int src = argc > 1 && argv[1][0] >= 'A' && argv[1][0] < 'A' + N ? argv[1][0] - 'A' : 0;
    int dist[N], prev[N], done[N] = {0};
    for (int i = 0; i < N; i++) { dist[i] = cost[src][i]; prev[i] = cost[src][i] < INF ? src : -1; }
    done[src] = 1;
    prev[src] = -1;

    printf("Dijkstra from %c\n", name[src]);
    for (int step = 1; step < N; step++) {
        int u = -1;
        for (int i = 0; i < N; i++)          /* closest node not yet finished */
            if (!done[i] && (u == -1 || dist[i] < dist[u])) u = i;
        if (dist[u] >= INF) break;
        done[u] = 1;
        for (int v = 0; v < N; v++)          /* relax edges out of u */
            if (!done[v] && cost[u][v] < INF && dist[u] + cost[u][v] < dist[v]) {
                dist[v] = dist[u] + cost[u][v];
                prev[v] = u;
            }
        printf("Step %d: add %c  |", step, name[u]);
        for (int i = 0; i < N; i++)
            if (i != src) printf(" %c=%d", name[i], dist[i]);
        printf("\n");
    }

    printf("\nDest  Cost  Path            Next hop\n");
    for (int d = 0; d < N; d++) {
        if (d == src) continue;
        int path[N], len = 0;
        for (int v = d; v != -1; v = prev[v]) path[len++] = v;
        printf("  %c   %4d  ", name[d], dist[d]);
        for (int k = len - 1; k >= 0; k--) printf("%c%s", name[path[k]], k ? "->" : "");
        printf("%*s%c\n", 16 - (3 * len - 2), "", name[path[len - 2]]);
    }
    return 0;
}
