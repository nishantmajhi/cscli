/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Decision Making and Looping (with a user-defined function, Unit 7)
 * Iterative factorial: multiplies n x (n-1) x ... x 2 in a for loop.
 * A long holds results up to 20! on 64-bit Linux (12! where long is 32 bits,
 * as on Windows). See recursive_factorial.c for the recursive version.
 * Build: gcc -Wall -Wextra -std=c11 factorial.c -o factorial
 * Run:   ./factorial      (reads n from standard input)
 */
#include <stdio.h>

long factorial(int n) {
    long product = 1;
    for (int i = n; i > 1; i--) {
        product *= i;
    }
    return product;
}

int main(void) {
    int num;
    printf("Enter a number: ");
    scanf("%d", &num);

    if (num < 0) {
        printf("Factorial of negative number can't be calculated!\n");
        return 1;
    }

    printf("Factorial of %d = %ld\n", num, factorial(num));
    return 0;
}
