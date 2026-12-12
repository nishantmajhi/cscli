/* Course: CSC115 C Programming
 * Unit 6: Arrays - Multidimensional Array
 * Multiplies two matrices (checking the column/row condition) using
 * functions that take 2D arrays.
 * Build: gcc -Wall -Wextra -std=c11 matrix_multiplication.c -o matrix_multiplication
 * Run:   ./matrix_multiplication        (no input)
 */
#include <stdio.h>
#define MAX 10

void printMatrix(const char *name, int m[][MAX], int rows, int cols) {
    printf("%s (%dx%d):\n", name, rows, cols);
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++)
            printf("%5d", m[i][j]);
        printf("\n");
    }
}

int main(void) {
    int a[MAX][MAX] = {{1, 2, 3}, {4, 5, 6}};          /* 2x3 */
    int b[MAX][MAX] = {{7, 8}, {9, 10}, {11, 12}};     /* 3x2 */
    int c[MAX][MAX] = {{0}};
    int r1 = 2, c1 = 3, r2 = 3, c2 = 2;

    if (c1 != r2) {
        printf("Multiplication not possible: columns of A != rows of B\n");
        return 1;
    }
    for (int i = 0; i < r1; i++)
        for (int j = 0; j < c2; j++)
            for (int k = 0; k < c1; k++)
                c[i][j] += a[i][k] * b[k][j];   /* row i of A . column j of B */

    printMatrix("A", a, r1, c1);
    printMatrix("B", b, r2, c2);
    printMatrix("A x B", c, r1, c2);
    return 0;
}
