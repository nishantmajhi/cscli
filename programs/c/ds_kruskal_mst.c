/* Course: CSC165 Discrete Structures
 * Unit 6.3: Minimum Spanning Trees (Kruskal's Algorithm)
 * Sorts edges by weight and adds each edge that does not form a circuit,
 * detecting circuits with a disjoint-set (union-find) structure.
 * Build: gcc -Wall -Wextra -std=c11 ds_kruskal_mst.c -o ds_kruskal_mst
 * Run:   ./ds_kruskal_mst        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct { int u, v, w; } Edge;

int parent[16];

int find(int x) { return parent[x] == x ? x : (parent[x] = find(parent[x])); }

int byWeight(const void *a, const void *b) { return ((const Edge *)a)->w - ((const Edge *)b)->w; }

int main(void) {
    const char *city[] = {"SF", "Chicago", "Denver", "NY", "Atlanta"};   /* Rosen's leased-lines example */
    Edge e[] = {
        {0, 1, 2000}, {0, 2, 1200}, {0, 3, 2000}, {0, 4, 2200}, {1, 2, 1300},
        {1, 3, 1000}, {1, 4, 700}, {2, 3, 1600}, {2, 4, 1400}, {3, 4, 800},
    };
    int n = 5, m = sizeof e / sizeof e[0];
    qsort(e, m, sizeof(Edge), byWeight);
    for (int i = 0; i < n; i++) parent[i] = i;

    int total = 0, taken = 0;
    printf("Edges in order of weight:\n");
    for (int i = 0; i < m && taken < n - 1; i++) {
        int ru = find(e[i].u), rv = find(e[i].v);
        printf("  %-8s - %-8s %5d : ", city[e[i].u], city[e[i].v], e[i].w);
        if (ru != rv) {                    /* different trees: no circuit */
            parent[ru] = rv;
            total += e[i].w;
            taken++;
            printf("added\n");
        } else {
            printf("rejected (forms a circuit)\n");
        }
    }
    printf("Minimum spanning tree weight = %d using %d edges\n", total, taken);
    return 0;
}
