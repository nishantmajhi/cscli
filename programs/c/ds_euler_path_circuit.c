/* Course: CSC165 Discrete Structures
 * Unit 6.2: Euler Path and Circuits
 * Uses the degree conditions (all even -> Euler circuit; exactly two odd
 * -> Euler path) and then finds the trail with Fleury's algorithm
 * (never cross a bridge unless forced). Includes Konigsberg.
 * Build: gcc -Wall -Wextra -std=c11 ds_euler_path_circuit.c -o ds_euler_path_circuit
 * Run:   ./ds_euler_path_circuit        (no input)
 */
#include <stdio.h>
#include <string.h>

#define MAXV 8

int n, adj[MAXV][MAXV];      /* multigraph: adj[u][v] = number of edges */

int reachable(int u, int seen[]) {
    int count = 1;
    seen[u] = 1;
    for (int v = 0; v < n; v++)
        if (adj[u][v] && !seen[v]) count += reachable(v, seen);
    return count;
}

/* edge u-v is usable if it is the only edge left, or not a bridge */
int validNext(int u, int v) {
    int deg = 0;
    for (int w = 0; w < n; w++) deg += adj[u][w];
    if (deg == 1) return 1;
    int seen[MAXV] = {0};
    int before = reachable(u, seen);
    adj[u][v]--; adj[v][u]--;
    memset(seen, 0, sizeof seen);
    int after = reachable(u, seen);
    adj[u][v]++; adj[v][u]++;
    return after == before;    /* removing it does not disconnect */
}

void fleury(int u) {
    for (int v = 0; v < n; v++)
        if (adj[u][v] && validNext(u, v)) {
            printf(" -> %c", 'a' + v);
            adj[u][v]--; adj[v][u]--;
            fleury(v);
            return;
        }
}

void analyse(const char *title, int nv, int edges[][2], int ne) {
    n = nv;
    memset(adj, 0, sizeof adj);
    for (int k = 0; k < ne; k++) { adj[edges[k][0]][edges[k][1]]++; adj[edges[k][1]][edges[k][0]]++; }
    int odd = 0, start = 0;
    printf("%s\n  degrees:", title);
    for (int u = 0; u < n; u++) {
        int d = 0;
        for (int v = 0; v < n; v++) d += adj[u][v];
        printf(" %c=%d", 'a' + u, d);
        if (d % 2) { odd++; start = u; }
    }
    printf("\n  odd-degree vertices: %d -> ", odd);
    if (odd == 0) printf("Euler circuit exists\n  ");
    else if (odd == 2) printf("Euler path (not circuit) exists\n  ");
    else { printf("no Euler path or circuit\n\n"); return; }
    printf("%c", 'a' + start);
    fleury(start);
    printf("\n\n");
}

int main(void) {
    int g1[][2] = {{0, 1}, {1, 2}, {2, 0}, {0, 3}, {3, 4}, {4, 0}};             /* bow-tie */
    int g2[][2] = {{0, 1}, {0, 2}, {1, 2}, {1, 3}, {2, 3}, {3, 4}, {2, 4}};     /* house */
    int kb[][2] = {{0, 1}, {0, 1}, {0, 2}, {0, 2}, {0, 3}, {1, 3}, {2, 3}};     /* Konigsberg */
    analyse("Bow-tie graph:", 5, g1, 6);
    analyse("House graph:", 5, g2, 7);
    analyse("Konigsberg bridges (a=island):", 4, kb, 7);
    return 0;
}
