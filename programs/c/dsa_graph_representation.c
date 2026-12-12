/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.4: Definition and Representation of Graphs
 * The same directed, weighted graph stored as an adjacency matrix and
 * as adjacency lists (array of linked lists); compares memory use and
 * the cost of edge queries.
 * Build: gcc -Wall -Wextra -std=c11 dsa_graph_representation.c -o dsa_graph_representation
 * Run:   ./dsa_graph_representation        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

#define V 5

typedef struct Edge { int to, weight; struct Edge *next; } Edge;

int matrix[V][V];          /* 0 = no edge, otherwise the weight */
Edge *list[V];             /* list[u] = edges leaving u */

void addEdge(int u, int v, int w) {
    matrix[u][v] = w;
    Edge *e = malloc(sizeof *e);
    e->to = v; e->weight = w;
    e->next = list[u];
    list[u] = e;
}

int main(void) {
    int edges[][3] = {{0, 1, 4}, {0, 2, 1}, {2, 1, 2}, {1, 3, 1}, {2, 3, 5}, {3, 4, 3}, {4, 0, 7}};
    int E = sizeof edges / sizeof edges[0];
    for (int i = 0; i < E; i++) addEdge(edges[i][0], edges[i][1], edges[i][2]);

    printf("Adjacency matrix (weights):\n    ");
    for (int j = 0; j < V; j++) printf("%3d", j);
    printf("\n");
    for (int i = 0; i < V; i++) {
        printf("%3d:", i);
        for (int j = 0; j < V; j++) printf("%3d", matrix[i][j]);
        printf("\n");
    }

    printf("\nAdjacency lists (to/weight):\n");
    for (int u = 0; u < V; u++) {
        printf("  %d:", u);
        for (Edge *e = list[u]; e; e = e->next) printf(" -> %d/%d", e->to, e->weight);
        printf("\n");
    }

    printf("\nOut-degree / in-degree:\n");
    for (int u = 0; u < V; u++) {
        int out = 0, in = 0;
        for (Edge *e = list[u]; e; e = e->next) out++;
        for (int x = 0; x < V; x++) if (matrix[x][u]) in++;
        printf("  vertex %d: out %d, in %d\n", u, out, in);
    }

    printf("\nIs there an edge 2->1? matrix: O(1) lookup -> %s\n", matrix[2][1] ? "yes" : "no");
    int found = 0;
    for (Edge *e = list[2]; e; e = e->next) if (e->to == 1) found = 1;
    printf("                      list: O(deg) scan  -> %s\n", found ? "yes" : "no");
    printf("Memory: matrix V*V = %d cells; lists V + E = %d entries (better for sparse graphs)\n", V * V, V + E);

    for (int u = 0; u < V; u++) while (list[u]) { Edge *t = list[u]; list[u] = t->next; free(t); }
    return 0;
}
