/* Course: CSC165 Discrete Structures
 * Unit 6.2: Graph Coloring
 * Greedy (Welsh-Powell: largest degree first) colouring, and the exact
 * chromatic number by backtracking with k = 1, 2, 3, ... colours.
 * Application: scheduling exams so that no student has a clash.
 * Build: gcc -Wall -Wextra -std=c11 ds_graph_coloring.c -o ds_graph_coloring
 * Run:   ./ds_graph_coloring        (no input)
 */
#include <stdio.h>

#define N 7

/* vertices are exams; an edge means some student takes both */
int G[N][N];
const char *exam[N] = {"Math", "Physics", "C", "Digital", "IIT", "English", "Stats"};
int color[N];

int safe(int v, int c) {
    for (int u = 0; u < N; u++) if (G[v][u] && color[u] == c) return 0;
    return 1;
}

int backtrack(int v, int k) {
    if (v == N) return 1;
    for (int c = 1; c <= k; c++)
        if (safe(v, c)) {
            color[v] = c;
            if (backtrack(v + 1, k)) return 1;
            color[v] = 0;
        }
    return 0;
}

int main(void) {
    int edges[][2] = {{0, 1}, {0, 2}, {0, 3}, {1, 2}, {1, 4}, {2, 3}, {2, 5}, {3, 6}, {4, 5}, {5, 6}, {0, 6}};
    for (unsigned k = 0; k < sizeof edges / sizeof edges[0]; k++)
        G[edges[k][0]][edges[k][1]] = G[edges[k][1]][edges[k][0]] = 1;

    /* Welsh-Powell: order vertices by decreasing degree */
    int deg[N], order[N];
    for (int v = 0; v < N; v++) {
        deg[v] = 0;
        for (int u = 0; u < N; u++) deg[v] += G[v][u];
        order[v] = v;
    }
    for (int i = 0; i < N; i++)
        for (int j = i + 1; j < N; j++)
            if (deg[order[j]] > deg[order[i]]) { int t = order[i]; order[i] = order[j]; order[j] = t; }
    for (int v = 0; v < N; v++) color[v] = 0;
    int used = 0;
    for (int i = 0; i < N; i++) {
        int v = order[i], c = 1;
        while (!safe(v, c)) c++;            /* smallest colour not used by a neighbour */
        color[v] = c;
        if (c > used) used = c;
    }
    printf("Greedy (Welsh-Powell) uses %d colours:\n", used);
    for (int v = 0; v < N; v++) printf("  %-8s (deg %d) -> slot %d\n", exam[v], deg[v], color[v]);

    for (int k = 1; k <= N; k++) {
        for (int v = 0; v < N; v++) color[v] = 0;
        if (backtrack(0, k)) {
            printf("\nChromatic number = %d. Exam timetable:\n", k);
            for (int c = 1; c <= k; c++) {
                printf("  Slot %d:", c);
                for (int v = 0; v < N; v++) if (color[v] == c) printf(" %s", exam[v]);
                printf("\n");
            }
            break;
        }
        printf("\n%d colour(s) are not enough", k);
    }
    return 0;
}
