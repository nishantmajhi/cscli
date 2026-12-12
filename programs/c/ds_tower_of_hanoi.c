/* Course: CSC165 Discrete Structures
 * Unit 4.2 / 5.3: Recursive Algorithms and Recurrence Relations
 * Tower of Hanoi: recursive solution, and the recurrence
 * H(n) = 2H(n-1) + 1, H(1) = 1, whose solution is 2^n - 1.
 * Build: gcc -Wall -Wextra -std=c11 ds_tower_of_hanoi.c -o ds_tower_of_hanoi
 * Run:   ./ds_tower_of_hanoi        (no input)
 */
#include <stdio.h>

long moves;

void hanoi(int n, char from, char to, char via) {
    if (n == 0) return;
    hanoi(n - 1, from, via, to);              /* move n-1 discs out of the way */
    moves++;
    printf("  move %2ld: disc %d  %c -> %c\n", moves, n, from, to);
    hanoi(n - 1, via, to, from);              /* put them back on top */
}

int main(void) {
    printf("Tower of Hanoi with 4 discs (A to C):\n");
    hanoi(4, 'A', 'C', 'B');

    printf("\n n   H(n) by recurrence   2^n - 1\n");
    long h = 0;
    for (int n = 1; n <= 20; n++) {
        h = 2 * h + 1;
        printf("%2d %15ld %12ld\n", n, h, (1L << n) - 1);
    }
    printf("For 64 discs: 2^64 - 1 = 18446744073709551615 moves.\n");
    return 0;
}
