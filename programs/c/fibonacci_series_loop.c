/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Decision Making and Looping
 * Prints the first n Fibonacci terms iteratively (compare with
 * fibonacci_recursive.c) and the sum of an arithmetic series.
 * Build: gcc -Wall -Wextra -std=c11 fibonacci_series_loop.c -o fibonacci_series_loop
 * Run:   ./fibonacci_series_loop        (no input)
 */
#include <stdio.h>

int main(void) {
    int n = 15;
    long a = 0, b = 1;
    printf("First %d Fibonacci terms: ", n);
    for (int i = 0; i < n; i++) {
        printf("%ld ", a);
        long next = a + b;
        a = b;
        b = next;
    }
    printf("\n");

    /* Sum of series 1 + 1/2 + 1/3 + ... + 1/n */
    double sum = 0;
    for (int i = 1; i <= 10; i++)
        sum += 1.0 / i;
    printf("1 + 1/2 + ... + 1/10 = %.6f\n", sum);

    /* Sum of squares 1^2 + 2^2 + ... + n^2 and check formula n(n+1)(2n+1)/6 */
    long sq = 0;
    for (int i = 1; i <= 20; i++)
        sq += (long)i * i;
    printf("Sum of squares 1..20 = %ld (formula gives %d)\n", sq, 20 * 21 * 41 / 6);
    return 0;
}
