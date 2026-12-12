/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Decision Making and Looping
 * Reverses the digits of an integer, checks for a palindrome number,
 * and counts/sums its digits.
 * Build: gcc -Wall -Wextra -std=c11 number_reverse_palindrome.c -o number_reverse_palindrome
 * Run:   ./number_reverse_palindrome        (no input)
 */
#include <stdio.h>

long reverse(long n) {
    long rev = 0;
    while (n != 0) {
        rev = rev * 10 + n % 10;   /* append last digit */
        n /= 10;                   /* drop last digit */
    }
    return rev;
}

int main(void) {
    long nums[] = {12321, 4567, 1001, 7};
    for (int i = 0; i < 4; i++) {
        long n = nums[i], r = reverse(n);
        int digits = 0, sum = 0;
        for (long t = n; t != 0; t /= 10) {
            digits++;
            sum += t % 10;
        }
        printf("n=%-6ld reverse=%-6ld digits=%d sum=%-3d %s\n", n, r, digits, sum,
               n == r ? "palindrome" : "not palindrome");
    }
    return 0;
}
