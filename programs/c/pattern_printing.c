/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Nested Loops
 * Classic pattern programs: right triangle, pyramid, inverted
 * triangle, number triangle, Floyd's triangle and Pascal's triangle.
 * Build: gcc -Wall -Wextra -std=c11 pattern_printing.c -o pattern_printing
 * Run:   ./pattern_printing        (no input)
 */
#include <stdio.h>

int main(void) {
    int n = 5;

    printf("Right triangle:\n");
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= i; j++) printf("* ");
        printf("\n");
    }

    printf("\nPyramid:\n");
    for (int i = 1; i <= n; i++) {
        for (int s = 1; s <= n - i; s++) printf(" ");     /* leading spaces */
        for (int j = 1; j <= 2 * i - 1; j++) printf("*");
        printf("\n");
    }

    printf("\nInverted triangle:\n");
    for (int i = n; i >= 1; i--) {
        for (int j = 1; j <= i; j++) printf("* ");
        printf("\n");
    }

    printf("\nNumber triangle:\n");
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= i; j++) printf("%d ", j);
        printf("\n");
    }

    printf("\nFloyd's triangle:\n");
    int k = 1;
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= i; j++) printf("%3d", k++);
        printf("\n");
    }

    printf("\nPascal's triangle:\n");
    for (int i = 0; i < n; i++) {
        for (int s = 0; s < n - i - 1; s++) printf("  ");
        int c = 1;                       /* C(i,0) */
        for (int j = 0; j <= i; j++) {
            printf("%4d", c);
            c = c * (i - j) / (j + 1);   /* C(i,j+1) from C(i,j) */
        }
        printf("\n");
    }

    printf("\nDiamond:\n");
    for (int i = 1; i <= 2 * n - 1; i++) {
        int row = i <= n ? i : 2 * n - i;
        for (int s = 0; s < n - row; s++) printf(" ");
        for (int j = 0; j < 2 * row - 1; j++) printf("*");
        printf("\n");
    }
    return 0;
}
