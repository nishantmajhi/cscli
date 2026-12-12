/* Course: CSC115 C Programming
 * Unit 9: Pointers - Pointers and (multidimensional) Arrays
 * Accessing a 2D array through pointers: *(*(a+i)+j), a pointer to
 * an array of columns, and a void pointer used generically.
 * Build: gcc -Wall -Wextra -std=c11 pointer_2d_array.c -o pointer_2d_array
 * Run:   ./pointer_2d_array        (no input)
 */
#include <stdio.h>

int main(void) {
    int a[2][3] = {{1, 2, 3}, {4, 5, 6}};

    printf("Using *(*(a + i) + j):\n");
    for (int i = 0; i < 2; i++) {
        for (int j = 0; j < 3; j++)
            printf("%d ", *(*(a + i) + j));    /* same as a[i][j] */
        printf("\n");
    }

    int (*row)[3] = a;                         /* pointer to an array of 3 ints */
    printf("row[1][2] = %d, sizeof(*row) = %zu bytes\n", row[1][2], sizeof(*row));

    int *p = &a[0][0];                         /* rows are stored one after another */
    printf("Row-major memory order: ");
    for (int k = 0; k < 6; k++) printf("%d ", *(p + k));
    printf("\n");

    /* void pointer: can point to any type, must be cast before use */
    void *vp;
    int i = 10;
    double d = 2.5;
    vp = &i;
    printf("void* -> int    : %d\n", *(int *)vp);
    vp = &d;
    printf("void* -> double : %.1f\n", *(double *)vp);

    /* NULL pointer check */
    int *np = NULL;
    printf("np is %s\n", np == NULL ? "NULL (safe to test, unsafe to dereference)" : "set");
    return 0;
}
