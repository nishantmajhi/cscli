/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.4: Minimum Spanning Trees - Kruskal's Algorithm
 * Sort edges by weight; take an edge if its ends are in different
 * components (union-find with path compression and union by rank).
 * O(E log E).
 * Build: gcc -Wall -Wextra -std=c11 dsa_kruskal_mst.c -o dsa_kruskal_mst
 * Run:   ./dsa_kruskal_mst        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct { int u, v, w; } Edge;

int parent[20], rnk[20];

int find(int x) {
    if (parent[x] != x) parent[x] = find(parent[x]);   /* path compression */
    return parent[x];
}

int unite(int a, int b) {
    a = find(a); b = find(b);
    if (a == b) return 0;                               /* same component: cycle */
    if (rnk[a] < rnk[b]) { int t = a; a = b; b = t; }
    parent[b] = a;
    if (rnk[a] == rnk[b]) rnk[a]++;
    return 1;
}

int cmp(const void *x, const void *y) { return ((const Edge *)x)->w - ((const Edge *)y)->w; }

int main(void) {
    int V = 7;
    Edge e[] = {
        {0, 1, 7}, {0, 3, 5}, {1, 2, 8}, {1, 3, 9}, {1, 4, 7}, {2, 4, 5},
        {3, 4, 15}, {3, 5, 6}, {4, 5, 8}, {4, 6, 9}, {5, 6, 11},
    };
    int E = sizeof e / sizeof e[0];
    qsort(e, E, sizeof(Edge), cmp);
    for (int i = 0; i < V; i++) { parent[i] = i; rnk[i] = 0; }

    int total = 0, count = 0;
    printf("Edge      Weight  Action\n");
    for (int i = 0; i < E && count < V - 1; i++) {
        int ok = unite(e[i].u, e[i].v);
        printf("%c - %c    %4d    %s\n", 'A' + e[i].u, 'A' + e[i].v, e[i].w, ok ? "accept" : "reject (cycle)");
        if (ok) { total += e[i].w; count++; }
    }
    printf("MST has %d edges, total weight %d\n", count, total);
    return 0;
}
