/* Course: CSC115 C Programming
 * Unit 7: Functions - Function Arguments and Return Types
 * The four categories: no args/no return, args/no return, no args/
 * return, args/return; plus returning multiple values via pointers.
 * Build: gcc -Wall -Wextra -std=c11 function_return_types.c -o function_return_types
 * Run:   ./function_return_types        (no input)
 */
#include <stdio.h>

void greet(void) {                         /* no arguments, no return value */
    printf("1. Hello from greet()\n");
}

void printArea(float l, float b) {         /* arguments, no return value */
    printf("2. Area of %.1f x %.1f rectangle = %.2f\n", l, b, l * b);
}

int readFixedNumber(void) {                /* no arguments, returns value */
    return 42;
}

float average(int a, int b, int c) {       /* arguments and return value */
    return (a + b + c) / 3.0f;
}

void minMax(const int a[], int n, int *min, int *max) {  /* "returns" two values */
    *min = *max = a[0];
    for (int i = 1; i < n; i++) {
        if (a[i] < *min) *min = a[i];
        if (a[i] > *max) *max = a[i];
    }
}

int main(void) {
    greet();
    printArea(4.0f, 2.5f);
    printf("3. readFixedNumber() returned %d\n", readFixedNumber());
    printf("4. average(70, 80, 95) = %.2f\n", average(70, 80, 95));
    int data[] = {5, 9, -2, 14, 7}, lo, hi;
    minMax(data, 5, &lo, &hi);
    printf("5. min = %d, max = %d (via pointer parameters)\n", lo, hi);
    return 0;
}
