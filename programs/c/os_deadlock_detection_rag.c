/* Course: CSC264 Operating Systems
 * Unit 3: Process Deadlocks - Detection with one instance per resource
 * Builds a resource-allocation graph (process and resource nodes), and uses
 * depth-first search to find a cycle. With single-instance resources a
 * cycle means deadlock. Edge P->R = request, R->P = assignment.
 * Build: gcc -Wall -Wextra -std=c11 os_deadlock_detection_rag.c -o os_deadlock_detection_rag
 * Run:   ./os_deadlock_detection_rag
 */
#include <stdio.h>

#define NP 4                 /* processes  P0..P3 -> nodes 0..3 */
#define NR 4                 /* resources  R0..R3 -> nodes 4..7 */
#define N (NP + NR)

static int adj[N][N];
static int color[N];         /* 0 = white, 1 = on stack (grey), 2 = done */
static int parent[N];

static void name(int v) {
    if (v < NP) printf("P%d", v);
    else printf("R%d", v - NP);
}

static int dfs(int u) {
    color[u] = 1;
    for (int v = 0; v < N; v++) {
        if (!adj[u][v]) continue;
        if (color[v] == 1) {             /* back edge: cycle found */
            printf("Cycle: ");
            name(v);
            int path[N], len = 0;
            for (int x = u; x != v; x = parent[x]) path[len++] = x;
            for (int k = len - 1; k >= 0; k--) { printf(" -> "); name(path[k]); }
            printf(" -> ");
            name(v);
            printf("\n");
            return 1;
        }
        if (color[v] == 0) {
            parent[v] = u;
            if (dfs(v)) return 1;
        }
    }
    color[u] = 2;
    return 0;
}

static void request(int p, int r) { adj[p][NP + r] = 1; }
static void assign(int r, int p) { adj[NP + r][p] = 1; }

int main(void) {
    /* P0 holds R0 and wants R1; P1 holds R1 and wants R2;
     * P2 holds R2 and wants R0; P3 holds R3 (not involved) */
    assign(0, 0); request(0, 1);
    assign(1, 1); request(1, 2);
    assign(2, 2); request(2, 0);
    assign(3, 3); request(3, 1);

    printf("Resource allocation graph edges:\n");
    for (int u = 0; u < N; u++)
        for (int v = 0; v < N; v++)
            if (adj[u][v]) {
                printf("  ");
                name(u);
                printf(u < NP ? " requests " : " assigned to ");
                name(v);
                printf("\n");
            }

    int found = 0;
    for (int v = 0; v < N && !found; v++)
        if (color[v] == 0) found = dfs(v);
    printf(found ? "DEADLOCK detected.\n" : "No cycle: no deadlock.\n");
    return 0;
}
