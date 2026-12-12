/* Course: CSC211 Data Structures and Algorithms
 * Unit 4: Recursion - Principle of Recursion, Recursion vs Iteration,
 * Tail Recursion; Factorial, Fibonacci Sequence, GCD
 * Each function is written recursively, tail-recursively and
 * iteratively, with call counts to discuss efficiency.
 * Build: gcc -Wall -Wextra -std=c11 dsa_recursion.c -o dsa_recursion
 * Run:   ./dsa_recursion        (no input)
 */
#include <stdio.h>

long calls;

long factRec(int n) { calls++; return n <= 1 ? 1 : n * factRec(n - 1); }   /* work after the call */
long factTail(int n, long acc) { calls++; return n <= 1 ? acc : factTail(n - 1, acc * n); }  /* call is last */
long factIter(int n) { long f = 1; for (int i = 2; i <= n; i++) f *= i; return f; }

long fibRec(int n) { calls++; return n < 2 ? n : fibRec(n - 1) + fibRec(n - 2); }
long fibTail(int n, long a, long b) { calls++; return n == 0 ? a : fibTail(n - 1, b, a + b); }
long fibIter(int n) { long a = 0, b = 1; while (n--) { long t = a + b; a = b; b = t; } return a; }

long memo[100];
long fibMemo(int n) {                      /* recursion with memoisation */
    calls++;
    if (n < 2) return n;
    if (memo[n]) return memo[n];
    return memo[n] = fibMemo(n - 1) + fibMemo(n - 2);
}

int gcdRec(int a, int b) { return b == 0 ? a : gcdRec(b, a % b); }   /* naturally tail recursive */
int gcdIter(int a, int b) { while (b) { int t = a % b; a = b; b = t; } return a; }

int main(void) {
    int n = 15;
    calls = 0; long f1 = factRec(n);      long c1 = calls;
    calls = 0; long f2 = factTail(n, 1);  long c2 = calls;
    printf("%d!: recursive=%ld (%ld calls), tail=%ld (%ld calls), iterative=%ld\n", n, f1, c1, f2, c2, factIter(n));

    n = 30;
    calls = 0; long r = fibRec(n);        long cr = calls;
    calls = 0; long t = fibTail(n, 0, 1); long ct = calls;
    calls = 0; long m = fibMemo(n);       long cm = calls;
    printf("fib(%d): recursive=%ld (%ld calls), tail=%ld (%ld calls), memo=%ld (%ld calls), iterative=%ld\n",
           n, r, cr, t, ct, m, cm, fibIter(n));

    printf("Fibonacci sequence: ");
    for (int i = 0; i < 15; i++) printf("%ld ", fibIter(i));
    printf("\n");

    printf("gcd(1071, 462): recursive=%d iterative=%d\n", gcdRec(1071, 462), gcdIter(1071, 462));
    return 0;
}
