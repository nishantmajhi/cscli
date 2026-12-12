/* Course: CSC165 Discrete Structures
 * Unit 6.3: Spanning Trees
 * Builds spanning trees of a connected graph by depth-first search
 * (backtracking) and by breadth-first search, listing tree edges.
 * Build: gcc -Wall -Wextra -std=c11 ds_spanning_tree_dfs_bfs.c -o ds_spanning_tree_dfs_bfs
 * Run:   ./ds_spanning_tree_dfs_bfs        (no input)
 */
#include <stdio.h>

#define N 8

int G[N][N], visited[N];
const char *name = "abcdefgh";

void dfs(int u) {
    visited[u] = 1;
    for (int v = 0; v < N; v++)
        if (G[u][v] && !visited[v]) {
            printf("  %c-%c\n", name[u], name[v]);   /* edge to an unvisited vertex joins the tree */
            dfs(v);
        }
}

int main(void) {
    int edges[][2] = {{0, 1}, {0, 2}, {1, 3}, {2, 3}, {3, 4}, {4, 5}, {4, 6}, {5, 7}, {6, 7}, {1, 4}, {2, 6}};
    int ne = sizeof edges / sizeof edges[0];
    for (int k = 0; k < ne; k++) G[edges[k][0]][edges[k][1]] = G[edges[k][1]][edges[k][0]] = 1;
    printf("Graph has %d vertices and %d edges; a spanning tree keeps %d edges.\n\n", N, ne, N - 1);

    printf("DFS spanning tree from a:\n");
    dfs(0);

    for (int i = 0; i < N; i++) visited[i] = 0;
    int queue[N], head = 0, tail = 0;
    visited[0] = 1;
    queue[tail++] = 0;
    printf("\nBFS spanning tree from a:\n");
    while (head < tail) {
        int u = queue[head++];
        for (int v = 0; v < N; v++)
            if (G[u][v] && !visited[v]) {
                visited[v] = 1;
                queue[tail++] = v;
                printf("  %c-%c\n", name[u], name[v]);
            }
    }
    return 0;
}
