/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.5: Shortest Path Algorithms - Dijkstra's Algorithm
 * Single-source shortest paths in a directed graph with non-negative
 * weights, using adjacency lists and a binary min-heap: O((V+E) log V).
 * Prints the distance and route to every vertex.
 * Build: gcc -Wall -Wextra -std=c11 dsa_dijkstra.c -o dsa_dijkstra
 * Run:   ./dsa_dijkstra        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <limits.h>

#define V 6
#define MAXE 32

typedef struct Edge { int to, w; struct Edge *next; } Edge;
typedef struct { int dist, v; } HeapItem;

Edge *adj[V];
HeapItem heap[MAXE + V];
int heapSize;

void addEdge(int u, int v, int w) {
    Edge *e = malloc(sizeof *e);
    e->to = v; e->w = w; e->next = adj[u]; adj[u] = e;
}

void push(int d, int v) {
    int i = heapSize++;
    while (i > 0 && heap[(i - 1) / 2].dist > d) { heap[i] = heap[(i - 1) / 2]; i = (i - 1) / 2; }
    heap[i].dist = d; heap[i].v = v;
}

HeapItem pop(void) {
    HeapItem top = heap[0], last = heap[--heapSize];
    int i = 0;
    while (2 * i + 1 < heapSize) {
        int c = 2 * i + 1;
        if (c + 1 < heapSize && heap[c + 1].dist < heap[c].dist) c++;
        if (last.dist <= heap[c].dist) break;
        heap[i] = heap[c];
        i = c;
    }
    heap[i] = last;
    return top;
}

void printRoute(const int prev[], int v) {
    if (prev[v] >= 0) { printRoute(prev, prev[v]); printf(" -> "); }
    printf("%c", 'A' + v);
}

int main(void) {
    int edges[][3] = {{0, 1, 10}, {0, 2, 3}, {2, 1, 4}, {1, 3, 2}, {2, 3, 8}, {2, 4, 2},
                      {4, 3, 5}, {3, 5, 6}, {4, 5, 12}};
    for (unsigned i = 0; i < sizeof edges / sizeof edges[0]; i++) addEdge(edges[i][0], edges[i][1], edges[i][2]);

    int dist[V], prev[V], done[V] = {0}, src = 0;
    for (int v = 0; v < V; v++) { dist[v] = INT_MAX; prev[v] = -1; }
    dist[src] = 0;
    push(0, src);
    while (heapSize > 0) {
        HeapItem it = pop();
        int u = it.v;
        if (done[u]) continue;               /* stale heap entry */
        done[u] = 1;
        printf("settle %c (distance %d)\n", 'A' + u, dist[u]);
        for (Edge *e = adj[u]; e; e = e->next)
            if (dist[u] + e->w < dist[e->to]) {        /* relaxation */
                dist[e->to] = dist[u] + e->w;
                prev[e->to] = u;
                push(dist[e->to], e->to);
            }
    }
    printf("\nShortest paths from %c:\n", 'A' + src);
    for (int v = 0; v < V; v++) {
        printf("  %c: ", 'A' + v);
        if (dist[v] == INT_MAX) { printf("unreachable\n"); continue; }
        printf("%2d  via ", dist[v]);
        printRoute(prev, v);
        printf("\n");
    }
    for (int u = 0; u < V; u++) while (adj[u]) { Edge *t = adj[u]; adj[u] = t->next; free(t); }
    return 0;
}
