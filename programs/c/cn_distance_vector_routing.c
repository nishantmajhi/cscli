/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - Distance vector routing (Bellman-Ford, as in RIP)
 * Each router starts knowing only its direct links; in every round it takes
 * its neighbours' vectors and applies D(x,y) = min over v { c(x,v) + D(v,y) }.
 * The rounds repeat until no table changes, then routing tables are printed.
 * Build: gcc -Wall -Wextra -std=c11 cn_distance_vector_routing.c -o cn_distance_vector_routing
 * Run:   ./cn_distance_vector_routing
 */
#include <stdio.h>
#include <string.h>

#define N 5
#define INF 999

int main(void) {
    const char name[N] = {'A', 'B', 'C', 'D', 'E'};
    int cost[N][N] = {          /* link costs, INF = no direct link */
        {0, 2, INF, 1, INF},
        {2, 0, 3, 2, INF},
        {INF, 3, 0, INF, 1},
        {1, 2, INF, 0, 4},
        {INF, INF, 1, 4, 0}};
    int dist[N][N], next_hop[N][N];

    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            dist[i][j] = cost[i][j];
            next_hop[i][j] = cost[i][j] < INF ? j : -1;
        }

    int round = 0, changed = 1;
    while (changed) {
        changed = 0;
        round++;
        int newd[N][N];
        memcpy(newd, dist, sizeof newd);
        /* every router x uses the vectors its neighbours had at the start of the round */
        for (int x = 0; x < N; x++)
            for (int v = 0; v < N; v++) {
                if (v == x || cost[x][v] >= INF) continue;   /* v must be a neighbour */
                for (int y = 0; y < N; y++)
                    if (cost[x][v] + dist[v][y] < newd[x][y]) {
                        newd[x][y] = cost[x][v] + dist[v][y];
                        next_hop[x][y] = v;
                        changed = 1;
                    }
            }
        memcpy(dist, newd, sizeof dist);
        if (changed) printf("Round %d: tables updated\n", round);
    }
    printf("Converged after %d rounds\n", round);

    for (int x = 0; x < N; x++) {
        printf("\nRouting table of %c\nDest  Cost  Next hop\n", name[x]);
        for (int y = 0; y < N; y++)
            printf("  %c   %4d     %c\n", name[y], dist[x][y],
                   y == x ? '-' : name[next_hop[x][y]]);
    }
    return 0;
}
