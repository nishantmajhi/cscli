/* Course: CSC115 C Programming
 * Unit 6: Arrays - Multidimensional Array
 * Transpose of a matrix, sum of diagonal (trace), row/column sums,
 * symmetric check, and subtraction of two matrices.
 * Build: gcc -Wall -Wextra -std=c11 matrix_transpose_operations.c -o matrix_transpose_operations
 * Run:   ./matrix_transpose_operations        (no input)
 */
#include <stdio.h>
#define N 3

void print(const char *title, int m[N][N]) {
    printf("%s:\n", title);
    for (int i = 0; i < N; i++) {
        for (int j = 0; j < N; j++) printf("%4d", m[i][j]);
        printf("\n");
    }
}

int main(void) {
    int a[N][N] = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}};
    int s[N][N] = {{1, 7, 3}, {7, 4, 5}, {3, 5, 6}};
    int t[N][N], d[N][N];

    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++)
            t[j][i] = a[i][j];          /* row becomes column */
    print("Matrix A", a);
    print("Transpose of A", t);

    int trace = 0;
    for (int i = 0; i < N; i++) trace += a[i][i];
    printf("Trace (main diagonal sum) = %d\n", trace);

    for (int i = 0; i < N; i++) {
        int rs = 0, cs = 0;
        for (int j = 0; j < N; j++) { rs += a[i][j]; cs += a[j][i]; }
        printf("Row %d sum = %d, Column %d sum = %d\n", i, rs, i, cs);
    }

    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++)
            d[i][j] = a[i][j] - s[i][j];
    print("Matrix S", s);
    print("A - S", d);

    int sym = 1;
    for (int i = 0; i < N && sym; i++)
        for (int j = 0; j < N; j++)
            if (s[i][j] != s[j][i]) { sym = 0; break; }
    printf("S is %ssymmetric; A is %ssymmetric\n", sym ? "" : "not ",
           a[0][1] == a[1][0] ? "" : "not ");
    return 0;
}
