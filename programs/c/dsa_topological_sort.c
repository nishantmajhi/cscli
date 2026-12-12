/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.4: Graphs - an application of graph traversal (topological sort)
 * Orders the vertices of a directed acyclic graph so every edge goes
 * forward: Kahn's algorithm (queue of in-degree 0 vertices) and the
 * DFS finishing-order method; detects cycles.
 * Build: gcc -Wall -Wextra -std=c11 dsa_topological_sort.c -o dsa_topological_sort
 * Run:   ./dsa_topological_sort        (no input)
 */
#include <stdio.h>

#define V 7

const char *course[V] = {"C Prog", "Disc Str", "DSA", "OOP", "DAA", "TOC", "Compiler"};
int adj[V][V];            /* adj[u][v] = 1: u is a prerequisite of v */
int state[V], order[V], pos;

int dfs(int u) {          /* returns 0 if a cycle is found */
    state[u] = 1;         /* 1 = on the current path */
    for (int v = 0; v < V; v++)
        if (adj[u][v]) {
            if (state[v] == 1) return 0;
            if (state[v] == 0 && !dfs(v)) return 0;
        }
    state[u] = 2;         /* finished */
    order[--pos] = u;     /* prepend: reverse finishing order */
    return 1;
}

int main(void) {
    int edges[][2] = {{0, 2}, {0, 3}, {1, 2}, {1, 5}, {2, 4}, {5, 6}, {4, 6}, {3, 4}};
    for (unsigned i = 0; i < sizeof edges / sizeof edges[0]; i++) adj[edges[i][0]][edges[i][1]] = 1;

    int indeg[V] = {0}, queue[V], head = 0, tail = 0, count = 0;
    for (int u = 0; u < V; u++) for (int v = 0; v < V; v++) indeg[v] += adj[u][v];
    for (int v = 0; v < V; v++) if (indeg[v] == 0) queue[tail++] = v;
    printf("Kahn's algorithm:");
    while (head < tail) {
        int u = queue[head++];
        printf(" [%s]", course[u]);
        count++;
        for (int v = 0; v < V; v++)
            if (adj[u][v] && --indeg[v] == 0) queue[tail++] = v;   /* all prerequisites done */
    }
    printf("\n%s\n", count == V ? "(valid order: no cycle)" : "(cycle detected)");

    pos = V;
    int ok = 1;
    for (int u = 0; u < V && ok; u++) if (state[u] == 0) ok = dfs(u);
    printf("DFS method:      ");
    if (ok) for (int i = 0; i < V; i++) printf(" [%s]", course[order[i]]);
    else printf(" cycle detected");
    printf("\n");

    adj[6][0] = 1;        /* add a cycle: Compiler -> C Prog */
    for (int u = 0; u < V; u++) state[u] = 0;
    pos = V;
    ok = 1;
    for (int u = 0; u < V && ok; u++) if (state[u] == 0) ok = dfs(u);
    printf("After adding edge Compiler -> C Prog: %s\n", ok ? "still acyclic" : "cycle detected, no topological order");
    return 0;
}
