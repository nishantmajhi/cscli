/* Course: CSC115 C Programming
 * Unit 7: Functions - Nested and Recursive Function
 * More recursive functions: sum of digits, power, sum of natural
 * numbers, reverse a string, decimal to binary, and a nested call.
 * Build: gcc -Wall -Wextra -std=c11 recursion_examples.c -o recursion_examples
 * Run:   ./recursion_examples        (no input)
 */
#include <stdio.h>
#include <string.h>

int sumDigits(int n) { return n == 0 ? 0 : n % 10 + sumDigits(n / 10); }

long power(int base, int exp) {        /* base case exp==0 */
    if (exp == 0) return 1;
    return base * power(base, exp - 1);
}

int sumN(int n) { return n <= 0 ? 0 : n + sumN(n - 1); }

void printBinary(int n) {             /* prints bits after the recursive call */
    if (n > 1) printBinary(n / 2);
    printf("%d", n % 2);
}

void reverse(char s[], int i, int j) {
    if (i >= j) return;
    char t = s[i]; s[i] = s[j]; s[j] = t;
    reverse(s, i + 1, j - 1);
}

int square(int x) { return x * x; }
int sumOfSquares(int a, int b) { return square(a) + square(b); }  /* nested call */

int main(void) {
    char word[] = "recursion";
    printf("sumDigits(9875)  = %d\n", sumDigits(9875));
    printf("power(2, 10)     = %ld\n", power(2, 10));
    printf("sumN(100)        = %d\n", sumN(100));
    printf("binary of 45     = ");
    printBinary(45);
    printf("\n");
    reverse(word, 0, (int)strlen(word) - 1);
    printf("reverse          = %s\n", word);
    printf("sumOfSquares(3,4)= %d\n", sumOfSquares(3, 4));
    return 0;
}
