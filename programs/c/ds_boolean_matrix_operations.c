/* Course: CSC165 Discrete Structures
 * Unit 2.2: Matrices - Zero-One Matrices, Boolean Matrix Operations
 * Join (OR), meet (AND), Boolean product and Boolean powers of 0-1
 * matrices, plus ordinary matrix product for comparison.
 * Build: gcc -Wall -Wextra -std=c11 ds_boolean_matrix_operations.c -o ds_boolean_matrix_operations
 * Run:   ./ds_boolean_matrix_operations        (no input)
 */
#include <stdio.h>
#include <string.h>

#define N 3

void print(const char *title, int m[N][N]) {
    printf("%s\n", title);
    for (int i = 0; i < N; i++) {
        printf("  [");
        for (int j = 0; j < N; j++) printf(" %d", m[i][j]);
        printf(" ]\n");
    }
}

void join(int a[N][N], int b[N][N], int r[N][N]) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) r[i][j] = a[i][j] || b[i][j];
}

void meet(int a[N][N], int b[N][N], int r[N][N]) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) r[i][j] = a[i][j] && b[i][j];
}

/* Boolean product: c_ij = (a_i1 AND b_1j) OR ... OR (a_in AND b_nj) */
void boolProduct(int a[N][N], int b[N][N], int r[N][N]) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            r[i][j] = 0;
            for (int k = 0; k < N; k++)
                r[i][j] = r[i][j] || (a[i][k] && b[k][j]);
        }
}

int main(void) {
    int A[N][N] = {{1, 0, 1}, {0, 1, 0}, {1, 1, 0}};
    int B[N][N] = {{0, 1, 0}, {1, 1, 0}, {0, 0, 1}};
    int R[N][N], P[N][N], T[N][N];

    print("A =", A);
    print("B =", B);
    join(A, B, R);  print("A v B (join) =", R);
    meet(A, B, R);  print("A ^ B (meet) =", R);
    boolProduct(A, B, R); print("A (.) B (Boolean product) =", R);

    for (int i = 0; i < N; i++)          /* ordinary product to compare */
        for (int j = 0; j < N; j++) {
            R[i][j] = 0;
            for (int k = 0; k < N; k++) R[i][j] += A[i][k] * B[k][j];
        }
    print("A * B (ordinary product) =", R);

    memcpy(P, A, sizeof P);              /* Boolean powers A^[2], A^[3] */
    for (int p = 2; p <= 3; p++) {
        boolProduct(P, A, T);
        memcpy(P, T, sizeof P);
        char title[32];
        snprintf(title, sizeof title, "A^[%d] =", p);
        print(title, P);
    }
    return 0;
}
