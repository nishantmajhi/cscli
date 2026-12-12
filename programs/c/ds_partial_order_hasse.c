/* Course: CSC165 Discrete Structures
 * Unit 6.1: Partial Ordering - posets, Hasse diagrams, extremal elements,
 * lattices and topological sorting
 * Uses the divisibility relation on {1,2,3,4,6,8,12,24}: checks it is a
 * partial order, lists Hasse diagram edges (covering pairs), minimal and
 * maximal elements, lub/glb, and a compatible total order.
 * Build: gcc -Wall -Wextra -std=c11 ds_partial_order_hasse.c -o ds_partial_order_hasse
 * Run:   ./ds_partial_order_hasse        (no input)
 */
#include <stdio.h>

#define N 8
static const int S[N] = {1, 2, 3, 4, 6, 8, 12, 24};

int leq(int i, int j) { return S[j] % S[i] == 0; }   /* S[i] divides S[j] */

int main(void) {
    int refl = 1, anti = 1, trans = 1;
    for (int a = 0; a < N; a++) {
        if (!leq(a, a)) refl = 0;
        for (int b = 0; b < N; b++) {
            if (a != b && leq(a, b) && leq(b, a)) anti = 0;
            for (int c = 0; c < N; c++) if (leq(a, b) && leq(b, c) && !leq(a, c)) trans = 0;
        }
    }
    printf("Divisibility on {1,2,3,4,6,8,12,24}: reflexive=%d antisymmetric=%d transitive=%d -> %s\n",
           refl, anti, trans, refl && anti && trans ? "poset" : "not a poset");

    printf("Hasse diagram edges (a covers b when no c lies strictly between):\n");
    for (int a = 0; a < N; a++)
        for (int b = 0; b < N; b++) {
            if (a == b || !leq(a, b)) continue;
            int between = 0;
            for (int c = 0; c < N; c++)
                if (c != a && c != b && leq(a, c) && leq(c, b)) between = 1;
            if (!between) printf("  %d -- %d\n", S[a], S[b]);
        }

    printf("Minimal:");
    for (int a = 0; a < N; a++) {
        int min = 1;
        for (int b = 0; b < N; b++) if (b != a && leq(b, a)) min = 0;
        if (min) printf(" %d", S[a]);
    }
    printf("   Maximal:");
    for (int a = 0; a < N; a++) {
        int max = 1;
        for (int b = 0; b < N; b++) if (b != a && leq(a, b)) max = 0;
        if (max) printf(" %d", S[a]);
    }
    printf("\n");

    /* Least upper bound and greatest lower bound of 4 and 6 */
    int x = 3, y = 4;   /* indices of 4 and 6 */
    int lub = -1, glb = -1;
    for (int u = 0; u < N; u++)
        if (leq(x, u) && leq(y, u) && (lub < 0 || leq(u, lub))) lub = u;
    for (int l = 0; l < N; l++)
        if (leq(l, x) && leq(l, y) && (glb < 0 || leq(glb, l))) glb = l;
    printf("lub(4,6) = %d, glb(4,6) = %d (every pair has both: a lattice)\n", S[lub], S[glb]);

    /* Topological sort: repeatedly remove a minimal element */
    int removed[N] = {0};
    printf("Topological sort (compatible total order):");
    for (int step = 0; step < N; step++)
        for (int a = 0; a < N; a++) {
            if (removed[a]) continue;
            int minimal = 1;
            for (int b = 0; b < N; b++) if (!removed[b] && b != a && leq(b, a)) minimal = 0;
            if (minimal) { printf(" %d", S[a]); removed[a] = 1; break; }
        }
    printf("\n");
    return 0;
}
