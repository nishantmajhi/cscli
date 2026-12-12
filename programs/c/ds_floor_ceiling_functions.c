/* Course: CSC165 Discrete Structures
 * Unit 1.2: Functions for Computer Science - Ceiling, Floor,
 * Boolean and Exponential Functions
 * Tabulates floor/ceiling (including negatives), uses them for
 * bytes-needed and pages problems, and shows a Boolean function table.
 * Build: gcc -Wall -Wextra -std=c11 ds_floor_ceiling_functions.c -o ds_floor_ceiling_functions -lm
 * Run:   ./ds_floor_ceiling_functions        (no input)
 */
#include <stdio.h>
#include <math.h>

int main(void) {
    double xs[] = {3.7, 3.0, -3.7, 0.5, -0.5};
    printf("%6s %8s %8s\n", "x", "floor", "ceil");
    for (int i = 0; i < 5; i++)
        printf("%6.1f %8.0f %8.0f\n", xs[i], floor(xs[i]), ceil(xs[i]));

    /* Integer ceiling without floating point: ceil(a/b) = (a + b - 1) / b */
    int bits = 100;
    printf("\nBytes needed to store %d bits = ceil(%d/8) = %d\n", bits, bits, (bits + 7) / 8);
    int records = 1234, perPage = 50;
    printf("Pages for %d records at %d per page = %d\n", records, perPage,
           (records + perPage - 1) / perPage);
    printf("floor(log2(1000)) + 1 = %d bits to write 1000 in binary\n",
           (int)floor(log2(1000)) + 1);

    /* Exponential function and its inverse, the logarithm */
    printf("\n%4s %8s %10s\n", "n", "2^n", "log2(n)");
    for (int n = 1; n <= 64; n *= 2)
        printf("%4d %8.0f %10.2f\n", n, pow(2, n > 20 ? 20 : n), log2(n));
    printf("(2^n capped at n=20 to keep the table short)\n");

    /* Boolean function F(x, y, z) = x'y + yz' as a table */
    printf("\nBoolean function F(x,y,z) = x'y + yz'\n x y z | F\n");
    for (int v = 0; v < 8; v++) {
        int x = (v >> 2) & 1, y = (v >> 1) & 1, z = v & 1;
        int F = (!x && y) || (y && !z);
        printf(" %d %d %d | %d\n", x, y, z, F);
    }
    return 0;
}
