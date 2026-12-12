/* Course: CSC165 Discrete Structures
 * Unit 6.1: Closure of Relations
 * Reflexive closure (R u I), symmetric closure (R u R^-1) and transitive
 * closure R* = R v R^[2] v ... v R^[n] using Boolean matrix powers.
 * Build: gcc -Wall -Wextra -std=c11 ds_relation_closures.c -o ds_relation_closures
 * Run:   ./ds_relation_closures        (no input)
 */
#include <stdio.h>
#include <string.h>

#define N 4

void print(const char *title, int M[N][N]) {
    printf("%s\n", title);
    for (int i = 0; i < N; i++) {
        printf("  ");
        for (int j = 0; j < N; j++) printf("%d ", M[i][j]);
        printf("\n");
    }
}

void boolProduct(int A[N][N], int B[N][N], int C[N][N]) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            C[i][j] = 0;
            for (int k = 0; k < N; k++) C[i][j] |= A[i][k] && B[k][j];
        }
}

int main(void) {
    int R[N][N] = {{0, 1, 0, 0}, {0, 0, 1, 0}, {1, 0, 0, 0}, {0, 0, 0, 1}};
    int ref[N][N], sym[N][N], star[N][N], power[N][N], tmp[N][N];
    print("R:", R);

    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            ref[i][j] = R[i][j] || i == j;          /* add the diagonal */
            sym[i][j] = R[i][j] || R[j][i];         /* add reversed pairs */
        }
    print("Reflexive closure R u I:", ref);
    print("Symmetric closure R u R^-1:", sym);

    memcpy(star, R, sizeof star);
    memcpy(power, R, sizeof power);
    for (int p = 2; p <= N; p++) {                  /* paths of length up to n suffice */
        boolProduct(power, R, tmp);
        memcpy(power, tmp, sizeof power);
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++) star[i][j] |= power[i][j];
    }
    print("Transitive closure R* (Boolean powers):", star);

    /* Equivalence closure = transitive closure of the reflexive symmetric closure */
    int eq[N][N];
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) eq[i][j] = sym[i][j] || i == j;
    for (int k = 0; k < N; k++)
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++) eq[i][j] |= eq[i][k] && eq[k][j];
    print("Smallest equivalence relation containing R:", eq);
    return 0;
}
