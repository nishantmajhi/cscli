/* Course: CSC165 Discrete Structures
 * Unit 6.2: Travelling Salesman Problem
 * Exact solution by exhaustive search over the Hamilton circuits through the
 * start city (pruning partial tours already too long), compared with
 * the fast nearest-neighbour heuristic.
 * Build: gcc -Wall -Wextra -std=c11 ds_travelling_salesman.c -o ds_travelling_salesman
 * Run:   ./ds_travelling_salesman        (no input)
 */
#include <stdio.h>
#include <limits.h>

#define N 5

const char *city[N] = {"Kathmandu", "Pokhara", "Butwal", "Biratnagar", "Janakpur"};
int d[N][N] = {          /* approximate road distances (km) */
    {0, 200, 260, 400, 225},
    {200, 0, 160, 560, 400},
    {260, 160, 0, 520, 380},
    {400, 560, 520, 0, 180},
    {225, 400, 380, 180, 0},
};

int best = INT_MAX, bestTour[N], tour[N], used[N], toursChecked;

void permute(int k, int length) {
    if (length >= best) return;                   /* cannot improve: prune */
    if (k == N) {
        toursChecked++;
        int total = length + d[tour[N - 1]][tour[0]];
        if (total < best) {
            best = total;
            for (int i = 0; i < N; i++) bestTour[i] = tour[i];
        }
        return;
    }
    for (int c = 1; c < N; c++)
        if (!used[c]) {
            used[c] = 1; tour[k] = c;
            permute(k + 1, length + d[tour[k - 1]][c]);
            used[c] = 0;
        }
}

int main(void) {
    tour[0] = 0; used[0] = 1;                     /* fix the start city */
    permute(1, 0);
    printf("Optimal tour (%d km; %d of the (n-1)! = 24 orderings reached the end, pruning cut the rest):\n  ", best, toursChecked);
    for (int i = 0; i < N; i++) printf("%s -> ", city[bestTour[i]]);
    printf("%s\n\n", city[0]);

    int visited[N] = {1, 0, 0, 0, 0}, cur = 0, total = 0;
    printf("Nearest-neighbour heuristic:\n  %s", city[0]);
    for (int step = 1; step < N; step++) {
        int next = -1;
        for (int c = 0; c < N; c++)
            if (!visited[c] && (next < 0 || d[cur][c] < d[cur][next])) next = c;
        visited[next] = 1;
        total += d[cur][next];
        cur = next;
        printf(" -> %s", city[cur]);
    }
    total += d[cur][0];
    printf(" -> %s\n  length %d km (%s optimal)\n", city[0], total, total == best ? "happens to be" : "not");
    return 0;
}
