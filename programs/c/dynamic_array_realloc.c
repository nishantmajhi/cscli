/* Course: CSC115 C Programming
 * Unit 9: Pointers - Dynamic Memory Allocation
 * A growable array: starts small with malloc and doubles its capacity
 * with realloc as elements are added; then a dynamic 2D matrix.
 * Build: gcc -Wall -Wextra -std=c11 dynamic_array_realloc.c -o dynamic_array_realloc
 * Run:   ./dynamic_array_realloc        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    int capacity = 2, size = 0;
    int *arr = malloc(capacity * sizeof *arr);
    if (arr == NULL) { printf("malloc failed\n"); return 1; }

    for (int v = 1; v <= 10; v++) {
        if (size == capacity) {               /* full: grow the block */
            capacity *= 2;
            int *tmp = realloc(arr, capacity * sizeof *arr);
            if (tmp == NULL) { free(arr); printf("realloc failed\n"); return 1; }
            arr = tmp;
            printf("Grew capacity to %d\n", capacity);
        }
        arr[size++] = v * v;
    }
    printf("Elements: ");
    for (int i = 0; i < size; i++) printf("%d ", arr[i]);
    printf("\n");
    free(arr);                                /* always release memory */

    /* Dynamic 2D array: an array of row pointers */
    int rows = 3, cols = 4;
    int **m = malloc(rows * sizeof *m);
    for (int i = 0; i < rows; i++) {
        m[i] = calloc(cols, sizeof **m);      /* calloc zero-fills */
        for (int j = 0; j < cols; j++) m[i][j] = i * cols + j;
    }
    printf("Dynamic %dx%d matrix:\n", rows, cols);
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) printf("%4d", m[i][j]);
        printf("\n");
    }
    for (int i = 0; i < rows; i++) free(m[i]);
    free(m);
    return 0;
}
