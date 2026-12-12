/* Course: CSC165 Discrete Structures
 * Unit 6.2: Graph Types (bipartite graphs) and Matching Theory
 * Tests bipartiteness by 2-colouring with BFS, then finds a maximum
 * matching with augmenting paths (Hall's theorem in action): applicants
 * and jobs.
 * Build: gcc -Wall -Wextra -std=c11 ds_bipartite_matching.c -o ds_bipartite_matching
 * Run:   ./ds_bipartite_matching        (no input)
 */
#include <stdio.h>
#include <string.h>

#define L 4   /* applicants */
#define R 4   /* jobs */

int can[L][R] = {           /* can[i][j]: applicant i qualifies for job j */
    {1, 1, 0, 0},
    {1, 0, 0, 0},
    {0, 1, 1, 1},
    {0, 0, 1, 0},
};
int matchOfJob[R], visited[R];

int tryAssign(int a) {      /* look for an augmenting path from applicant a */
    for (int j = 0; j < R; j++)
        if (can[a][j] && !visited[j]) {
            visited[j] = 1;
            if (matchOfJob[j] < 0 || tryAssign(matchOfJob[j])) {
                matchOfJob[j] = a;
                return 1;
            }
        }
    return 0;
}

int isBipartite(int n, int G[][6], int color[]) {
    int queue[6];
    for (int i = 0; i < n; i++) color[i] = -1;
    for (int s = 0; s < n; s++) {
        if (color[s] != -1) continue;
        int head = 0, tail = 0;
        color[s] = 0;
        queue[tail++] = s;
        while (head < tail) {
            int u = queue[head++];
            for (int v = 0; v < n; v++)
                if (G[u][v]) {
                    if (color[v] == -1) { color[v] = 1 - color[u]; queue[tail++] = v; }
                    else if (color[v] == color[u]) return 0;   /* odd cycle */
                }
        }
    }
    return 1;
}

int main(void) {
    int C6[6][6] = {{0}}, color[6];
    for (int i = 0; i < 6; i++) C6[i][(i + 1) % 6] = C6[(i + 1) % 6][i] = 1;
    printf("C6 bipartite? %s  colours:", isBipartite(6, C6, color) ? "yes" : "no");
    for (int i = 0; i < 6; i++) printf(" %d", color[i]);
    int K3[6][6] = {{0, 1, 1}, {1, 0, 1}, {1, 1, 0}};
    printf("\nK3 bipartite? %s (contains an odd cycle)\n\n", isBipartite(3, K3, color) ? "yes" : "no");

    const char *who[L] = {"Asha", "Bimal", "Chetan", "Dipa"};
    const char *job[R] = {"Coding", "Design", "Testing", "Docs"};
    memset(matchOfJob, -1, sizeof matchOfJob);
    int size = 0;
    for (int a = 0; a < L; a++) {
        memset(visited, 0, sizeof visited);
        if (tryAssign(a)) size++;
    }
    printf("Maximum matching has %d edges%s:\n", size, size == L ? " (complete matching)" : "");
    for (int j = 0; j < R; j++)
        if (matchOfJob[j] >= 0) printf("  %-7s -> %s\n", who[matchOfJob[j]], job[j]);
    return 0;
}
