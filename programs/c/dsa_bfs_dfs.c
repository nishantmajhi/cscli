/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.4: Graph Traversal - Breadth First Search and Depth First Search
 * BFS with a queue (gives shortest paths in edges), DFS recursively and
 * iteratively with a stack; also connectivity and a path from BFS parents.
 * Build: gcc -Wall -Wextra -std=c11 dsa_bfs_dfs.c -o dsa_bfs_dfs
 * Run:   ./dsa_bfs_dfs        (no input)
 */
#include <stdio.h>
#include <string.h>

#define V 8

int adj[V][V];
int visited[V];

void bfs(int s, int parent[], int dist[]) {
    int queue[V], head = 0, tail = 0;
    memset(visited, 0, sizeof visited);
    for (int i = 0; i < V; i++) { parent[i] = -1; dist[i] = -1; }
    visited[s] = 1; dist[s] = 0;
    queue[tail++] = s;
    printf("BFS from %d:", s);
    while (head < tail) {
        int u = queue[head++];                  /* dequeue */
        printf(" %d", u);
        for (int v = 0; v < V; v++)
            if (adj[u][v] && !visited[v]) {
                visited[v] = 1;                 /* mark when enqueued */
                parent[v] = u;
                dist[v] = dist[u] + 1;
                queue[tail++] = v;
            }
    }
    printf("\n");
}

void dfsRecursive(int u) {
    visited[u] = 1;
    printf(" %d", u);
    for (int v = 0; v < V; v++)
        if (adj[u][v] && !visited[v]) dfsRecursive(v);
}

void dfsIterative(int s) {
    int stack[V * V], top = -1;
    memset(visited, 0, sizeof visited);
    stack[++top] = s;
    printf("DFS (iterative, stack) from %d:", s);
    while (top >= 0) {
        int u = stack[top--];
        if (visited[u]) continue;
        visited[u] = 1;
        printf(" %d", u);
        for (int v = V - 1; v >= 0; v--)        /* push in reverse so smaller is visited first */
            if (adj[u][v] && !visited[v]) stack[++top] = v;
    }
    printf("\n");
}

void printPath(const int parent[], int v) {
    if (parent[v] >= 0) { printPath(parent, parent[v]); printf(" -> "); }
    printf("%d", v);
}

int main(void) {
    int edges[][2] = {{0, 1}, {0, 2}, {1, 3}, {1, 4}, {2, 5}, {4, 5}, {5, 6}};   /* vertex 7 isolated */
    for (unsigned i = 0; i < sizeof edges / sizeof edges[0]; i++)
        adj[edges[i][0]][edges[i][1]] = adj[edges[i][1]][edges[i][0]] = 1;

    int parent[V], dist[V];
    bfs(0, parent, dist);
    printf("Distances (edges) from 0:");
    for (int v = 0; v < V; v++) printf(" %d:%d", v, dist[v]);
    printf("\nShortest path 0 to 6: ");
    printPath(parent, 6);
    printf("\n");

    memset(visited, 0, sizeof visited);
    printf("DFS (recursive) from 0:");
    dfsRecursive(0);
    printf("\n");
    dfsIterative(0);

    int components = 0;
    memset(visited, 0, sizeof visited);
    for (int v = 0; v < V; v++)
        if (!visited[v]) { components++; printf("Component %d:", components); dfsRecursive(v); printf("\n"); }
    printf("Graph is %sconnected (%d components)\n", components == 1 ? "" : "not ", components);
    return 0;
}
