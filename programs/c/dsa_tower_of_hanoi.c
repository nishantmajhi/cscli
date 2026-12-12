/* Course: CSC211 Data Structures and Algorithms
 * Unit 4.2: Tower of Hanoi (TOH)
 * Move n discs from source to destination using an auxiliary peg,
 * never placing a larger disc on a smaller one; needs 2^n - 1 moves.
 * Build: gcc -Wall -Wextra -std=c11 dsa_tower_of_hanoi.c -o dsa_tower_of_hanoi
 * Run:   ./dsa_tower_of_hanoi [n]        (default n = 3)
 */
#include <stdio.h>
#include <stdlib.h>

long moveCount = 0;

void toh(int n, char src, char dst, char aux) {
    if (n == 1) {                                 /* base case */
        printf("Move disc 1 from %c to %c\n", src, dst);
        moveCount++;
        return;
    }
    toh(n - 1, src, aux, dst);                    /* 1. move n-1 discs to aux */
    printf("Move disc %d from %c to %c\n", n, src, dst);   /* 2. move largest */
    moveCount++;
    toh(n - 1, aux, dst, src);                    /* 3. move n-1 discs onto it */
}

int main(int argc, char *argv[]) {
    int n = argc > 1 ? atoi(argv[1]) : 3;
    if (n < 1 || n > 20) { printf("Choose 1 <= n <= 20\n"); return 1; }
    printf("Tower of Hanoi with %d discs (A = source, C = destination, B = auxiliary)\n", n);
    toh(n, 'A', 'C', 'B');
    printf("Total moves: %ld (2^%d - 1 = %ld)\n", moveCount, n, (1L << n) - 1);
    return 0;
}
