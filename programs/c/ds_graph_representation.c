/* Course: CSC165 Discrete Structures
 * Unit 6.2: Graph Basics, Graph Types, Graph Representation
 * Builds an undirected graph from an edge list and shows its adjacency
 * list, adjacency matrix and incidence matrix, vertex degrees, the
 * handshaking theorem, and in/out degrees of a directed graph.
 * Build: gcc -Wall -Wextra -std=c11 ds_graph_representation.c -o ds_graph_representation
 * Run:   ./ds_graph_representation        (no input)
 */
#include <stdio.h>

#define V 5
#define E 7

int main(void) {
    const char name[V] = {'a', 'b', 'c', 'd', 'e'};
    int edges[E][2] = {{0, 1}, {0, 2}, {1, 2}, {1, 3}, {2, 3}, {3, 4}, {2, 4}};
    int adj[V][V] = {{0}}, inc[V][E] = {{0}};

    for (int k = 0; k < E; k++) {
        int u = edges[k][0], v = edges[k][1];
        adj[u][v] = adj[v][u] = 1;
        inc[u][k] = inc[v][k] = 1;
    }

    printf("Adjacency list:\n");
    for (int i = 0; i < V; i++) {
        printf("  %c:", name[i]);
        for (int j = 0; j < V; j++) if (adj[i][j]) printf(" %c", name[j]);
        printf("\n");
    }

    printf("Adjacency matrix:\n     a b c d e\n");
    for (int i = 0; i < V; i++) {
        printf("  %c [", name[i]);
        for (int j = 0; j < V; j++) printf(" %d", adj[i][j]);
        printf(" ]\n");
    }

    printf("Incidence matrix (columns are edges e1..e7):\n     ");
    for (int k = 0; k < E; k++) printf("e%d ", k + 1);
    printf("\n");
    for (int i = 0; i < V; i++) {
        printf("  %c  ", name[i]);
        for (int k = 0; k < E; k++) printf("%d  ", inc[i][k]);
        printf("\n");
    }

    int sum = 0;
    printf("Degrees:");
    for (int i = 0; i < V; i++) {
        int d = 0;
        for (int j = 0; j < V; j++) d += adj[i][j];
        printf(" deg(%c)=%d", name[i], d);
        sum += d;
    }
    printf("\nHandshaking theorem: sum of degrees = %d = 2|E| = %d\n", sum, 2 * E);

    int complete = 1;
    for (int i = 0; i < V; i++) for (int j = 0; j < V; j++) if (i != j && !adj[i][j]) complete = 0;
    printf("Is it complete (K5)? %s. K5 would have %d edges.\n", complete ? "yes" : "no", V * (V - 1) / 2);

    /* Directed graph: in-degree and out-degree */
    int dir[4][4] = {{0, 1, 1, 0}, {0, 0, 1, 0}, {1, 0, 0, 1}, {0, 0, 0, 1}};   /* loop at vertex 3 */
    printf("\nDirected graph:\n");
    int tin = 0, tout = 0;
    for (int i = 0; i < 4; i++) {
        int in = 0, out = 0;
        for (int j = 0; j < 4; j++) { out += dir[i][j]; in += dir[j][i]; }
        printf("  v%d: in=%d out=%d\n", i, in, out);
        tin += in;
        tout += out;
    }
    printf("  sum in-degrees = sum out-degrees = %d = |E|\n", tin == tout ? tin : -1);
    return 0;
}
