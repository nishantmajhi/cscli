/* Course: CSC165 Discrete Structures
 * Unit 6.1: Relations and their Properties, Representing Relations
 * Represents a relation on {1..n} as a 0-1 matrix and checks whether it
 * is reflexive, irreflexive, symmetric, antisymmetric, asymmetric and
 * transitive; also composition and inverse of relations.
 * Build: gcc -Wall -Wextra -std=c11 ds_relation_properties.c -o ds_relation_properties
 * Run:   ./ds_relation_properties        (no input)
 */
#include <stdio.h>

#define N 4

int reflexive(int R[N][N])   { for (int i = 0; i < N; i++) if (!R[i][i]) return 0; return 1; }
int irreflexive(int R[N][N]) { for (int i = 0; i < N; i++) if (R[i][i]) return 0; return 1; }
int symmetric(int R[N][N]) {
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (R[i][j] != R[j][i]) return 0;
    return 1;
}
int antisymmetric(int R[N][N]) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) if (i != j && R[i][j] && R[j][i]) return 0;
    return 1;
}
int transitive(int R[N][N]) {
    for (int a = 0; a < N; a++)
        for (int b = 0; b < N; b++)
            for (int c = 0; c < N; c++)
                if (R[a][b] && R[b][c] && !R[a][c]) return 0;   /* (a,b),(b,c) but no (a,c) */
    return 1;
}

void describe(const char *name, int R[N][N]) {
    printf("%s = {", name);
    int first = 1;
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++)
            if (R[i][j]) { printf(first ? "(%d,%d)" : ", (%d,%d)", i + 1, j + 1); first = 0; }
    printf("}\n");
    int s = symmetric(R), as = antisymmetric(R), ir = irreflexive(R), r = reflexive(R), t = transitive(R);
    printf("  reflexive:%s irreflexive:%s symmetric:%s antisymmetric:%s asymmetric:%s transitive:%s\n",
           r ? "Y" : "N", ir ? "Y" : "N", s ? "Y" : "N", as ? "Y" : "N", (as && ir) ? "Y" : "N",
           t ? "Y" : "N");
    if (r && s && t) printf("  -> an equivalence relation\n");
    if (r && as && t) printf("  -> a partial ordering\n");
}

int main(void) {
    int R1[N][N] = {{1, 1, 0, 0}, {1, 1, 0, 0}, {0, 0, 1, 1}, {0, 0, 1, 1}};
    int R2[N][N] = {{1, 1, 1, 1}, {0, 1, 1, 1}, {0, 0, 1, 1}, {0, 0, 0, 1}};   /* <= */
    int R3[N][N] = {{0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1}, {0, 0, 0, 0}};
    int R4[N][N] = {{0, 1, 0, 1}, {1, 0, 1, 0}, {0, 1, 0, 1}, {1, 0, 1, 0}};
    describe("R1", R1);
    describe("R2 (<=)", R2);
    describe("R3", R3);
    describe("R4", R4);

    /* Composition S o R: (a,c) if (a,b) in R and (b,c) in S; matrix = Boolean product M_R (.) M_S */
    int comp[N][N], inv[N][N];
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            comp[i][j] = 0;
            for (int k = 0; k < N; k++) comp[i][j] |= R3[i][k] && R3[k][j];
            inv[i][j] = R3[j][i];
        }
    describe("R3 o R3", comp);
    describe("R3 inverse", inv);
    return 0;
}
