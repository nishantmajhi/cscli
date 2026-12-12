/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Decision Making and Looping
 * Checks whether a number is prime (loop up to sqrt(n) with break) and
 * prints all primes in a range.
 * Build: gcc -Wall -Wextra -std=c11 prime_number.c -o prime_number
 * Run:   ./prime_number        (no input)
 */
#include <stdio.h>

int isPrime(int n) {
    if (n < 2)
        return 0;
    for (int i = 2; i * i <= n; i++) {
        if (n % i == 0)
            return 0;          /* found a divisor -> not prime */
    }
    return 1;
}

int main(void) {
    int tests[] = {1, 2, 17, 21, 97, 100};
    for (int i = 0; i < 6; i++)
        printf("%3d is %s\n", tests[i], isPrime(tests[i]) ? "prime" : "not prime");

    printf("\nPrimes between 1 and 100:\n");
    int count = 0;
    for (int n = 1; n <= 100; n++) {
        if (isPrime(n)) {
            printf("%4d", n);
            if (++count % 10 == 0)
                printf("\n");
        }
    }
    printf("\nTotal: %d primes\n", count);
    return 0;
}
