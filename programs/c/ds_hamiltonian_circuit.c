/* Course: CSC165 Discrete Structures
 * Unit 6.2: Hamiltonian Path and Circuits
 * Backtracking search for a Hamilton circuit (and path), with Dirac's
 * sufficient condition deg(v) >= n/2 checked first.
 * Build: gcc -Wall -Wextra -std=c11 ds_hamiltonian_circuit.c -o ds_hamiltonian_circuit
 * Run:   ./ds_hamiltonian_circuit        (no input)
 */
#include <stdio.h>
#include <string.h>

#define MAXV 8

int n, G[MAXV][MAXV], path[MAXV], used[MAXV];

int extend(int pos, int needCycle) {
    if (pos == n)
        return !needCycle || G[path[n - 1]][path[0]];   /* close the cycle? */
    for (int v = 0; v < n; v++)
        if (!used[v] && G[path[pos - 1]][v]) {
            used[v] = 1; path[pos] = v;
            if (extend(pos + 1, needCycle)) return 1;
            used[v] = 0;                                /* backtrack */
        }
    return 0;
}

void analyse(const char *title, int nv, int edges[][2], int ne) {
    n = nv;
    memset(G, 0, sizeof G);
    for (int k = 0; k < ne; k++) G[edges[k][0]][edges[k][1]] = G[edges[k][1]][edges[k][0]] = 1;
    printf("%s\n", title);
    int dirac = 1;
    for (int u = 0; u < n; u++) {
        int d = 0;
        for (int v = 0; v < n; v++) d += G[u][v];
        if (2 * d < n) dirac = 0;
    }
    printf("  Dirac's condition (all deg >= n/2): %s\n", dirac ? "holds -> circuit guaranteed" : "fails (inconclusive)");
    for (int cycle = 1; cycle >= 0; cycle--) {
        int ok = 0;
        for (int s = 0; s < n && !ok; s++) {           /* a path may need any start */
            memset(used, 0, sizeof used);
            path[0] = s; used[s] = 1;
            ok = extend(1, cycle);
            if (cycle) break;                          /* for a circuit, start 0 suffices */
        }
        printf("  Hamilton %s: ", cycle ? "circuit" : "path");
        if (ok) {
            for (int i = 0; i < n; i++) printf("%c ", 'a' + path[i]);
            if (cycle) printf("%c", 'a' + path[0]);
            printf("\n");
        } else printf("none\n");
    }
    printf("\n");
}

int main(void) {
    int g1[][2] = {{0, 1}, {1, 2}, {2, 3}, {3, 4}, {4, 0}, {0, 2}, {1, 3}};
    int g2[][2] = {{0, 1}, {1, 2}, {2, 3}, {1, 3}, {3, 4}};    /* pendant vertex: no circuit */
    int k4[][2] = {{0, 1}, {0, 2}, {0, 3}, {1, 2}, {1, 3}, {2, 3}};
    int star[][2] = {{0, 1}, {0, 2}, {0, 3}};
    analyse("G1 (5-cycle with chords):", 5, g1, 7);
    analyse("G2:", 5, g2, 5);
    analyse("K4:", 4, k4, 6);
    analyse("Star K1,3:", 4, star, 3);
    return 0;
}
