/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.4: Minimum Spanning Trees - Prim's Algorithm
 * Grow one tree from a start vertex, each step adding the cheapest edge
 * that joins a tree vertex to a non-tree vertex. O(V^2) with a matrix.
 * Same graph as dsa_kruskal_mst.c, so the total weights can be compared.
 * Build: gcc -Wall -Wextra -std=c11 dsa_prim_mst.c -o dsa_prim_mst
 * Run:   ./dsa_prim_mst        (no input)
 */
#include <stdio.h>
#include <limits.h>

#define V 7

int main(void) {
    int g[V][V] = {{0}};
    int edges[][3] = {{0, 1, 7}, {0, 3, 5}, {1, 2, 8}, {1, 3, 9}, {1, 4, 7}, {2, 4, 5},
                      {3, 4, 15}, {3, 5, 6}, {4, 5, 8}, {4, 6, 9}, {5, 6, 11}};
    for (unsigned i = 0; i < sizeof edges / sizeof edges[0]; i++)
        g[edges[i][0]][edges[i][1]] = g[edges[i][1]][edges[i][0]] = edges[i][2];

    int key[V], parent[V], inTree[V];
    for (int v = 0; v < V; v++) { key[v] = INT_MAX; parent[v] = -1; inTree[v] = 0; }
    key[0] = 0;                              /* start at A */

    int total = 0;
    for (int step = 0; step < V; step++) {
        int u = -1;
        for (int v = 0; v < V; v++)          /* cheapest vertex not yet in the tree */
            if (!inTree[v] && (u < 0 || key[v] < key[u])) u = v;
        inTree[u] = 1;
        if (parent[u] >= 0) {
            printf("add edge %c - %c (weight %d)\n", 'A' + parent[u], 'A' + u, key[u]);
            total += key[u];
        } else printf("start at %c\n", 'A' + u);
        for (int v = 0; v < V; v++)          /* update keys of neighbours */
            if (g[u][v] && !inTree[v] && g[u][v] < key[v]) { key[v] = g[u][v]; parent[v] = u; }
    }
    printf("MST total weight = %d\n", total);
    return 0;
}
