/* Course: CSC115 C Programming
 * Unit 9: Pointers - Pointers and Functions
 * Pointer to a function, an array of function pointers (menu-style
 * calculator) and passing a function as an argument (callback).
 * Build: gcc -Wall -Wextra -std=c11 function_pointers.c -o function_pointers
 * Run:   ./function_pointers        (no input)
 */
#include <stdio.h>

int add(int a, int b) { return a + b; }
int sub(int a, int b) { return a - b; }
int mul(int a, int b) { return a * b; }
int divide(int a, int b) { return b ? a / b : 0; }

/* apply() receives a function as a parameter */
int apply(int (*op)(int, int), int x, int y) { return op(x, y); }

int ascending(int a, int b) { return a > b; }
int descending(int a, int b) { return a < b; }

void sortWith(int arr[], int n, int (*outOfOrder)(int, int)) {
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < n - 1 - i; j++)
            if (outOfOrder(arr[j], arr[j + 1])) {
                int t = arr[j]; arr[j] = arr[j + 1]; arr[j + 1] = t;
            }
}

int main(void) {
    int (*fp)(int, int) = add;                 /* pointer to function */
    printf("fp = add, fp(6, 3) = %d\n", fp(6, 3));

    int (*ops[])(int, int) = {add, sub, mul, divide};
    const char *symbols = "+-*/";
    for (int i = 0; i < 4; i++)
        printf("20 %c 4 = %d\n", symbols[i], ops[i](20, 4));

    printf("apply(mul, 7, 8) = %d\n", apply(mul, 7, 8));

    int a[] = {5, 2, 9, 1, 7};
    sortWith(a, 5, ascending);
    printf("ascending : %d %d %d %d %d\n", a[0], a[1], a[2], a[3], a[4]);
    sortWith(a, 5, descending);
    printf("descending: %d %d %d %d %d\n", a[0], a[1], a[2], a[3], a[4]);
    return 0;
}
