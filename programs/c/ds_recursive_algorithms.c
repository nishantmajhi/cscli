/* Course: CSC165 Discrete Structures
 * Unit 4.2: Recursive Definitions and Recursive Algorithms
 * Recursive definitions turned into algorithms: factorial, a^n, gcd,
 * Fibonacci (and its exponential call count vs iteration), recursive
 * linear search, and the Ackermann function.
 * Build: gcc -Wall -Wextra -std=c11 ds_recursive_algorithms.c -o ds_recursive_algorithms
 * Run:   ./ds_recursive_algorithms        (no input)
 */
#include <stdio.h>

long calls;

long factorial(int n) { return n == 0 ? 1 : n * factorial(n - 1); }

/* a^n with the recursive definition a^0 = 1, a^(n) = a * a^(n-1) */
long power(long a, int n) { return n == 0 ? 1 : a * power(a, n - 1); }

/* Faster: a^n = (a^(n/2))^2 (times a if n is odd) */
long fastPower(long a, int n) {
    if (n == 0) return 1;
    long half = fastPower(a, n / 2);
    return n % 2 ? half * half * a : half * half;
}

long gcd(long a, long b) { return a == 0 ? b : gcd(b % a, a); }

long fib(int n) { calls++; return n <= 1 ? n : fib(n - 1) + fib(n - 2); }

long fibIter(int n) {
    long a = 0, b = 1;
    for (int i = 0; i < n; i++) { long t = a + b; a = b; b = t; }
    return a;
}

int linearSearch(const int a[], int i, int j, int x) {
    if (a[i] == x) return i;
    if (i == j) return -1;
    return linearSearch(a, i + 1, j, x);
}

long ackermann(long m, long n) {
    if (m == 0) return n + 1;
    if (n == 0) return ackermann(m - 1, 1);
    return ackermann(m - 1, ackermann(m, n - 1));
}

int main(void) {
    printf("10!            = %ld\n", factorial(10));
    printf("3^13           = %ld (fast: %ld)\n", power(3, 13), fastPower(3, 13));
    printf("gcd(5, 8)      = %ld, gcd(91, 287) = %ld\n", gcd(5, 8), gcd(91, 287));
    for (int n = 10; n <= 30; n += 10) {
        calls = 0;
        long f = fib(n);
        printf("fib(%d) = %ld: recursive calls = %ld, iterative steps = %d (iter value %ld)\n",
               n, f, calls, n, fibIter(n));
    }
    int arr[] = {4, 8, 15, 16, 23, 42};
    printf("recursive linear search for 23: index %d\n", linearSearch(arr, 0, 5, 23));
    printf("Ackermann A(2,3) = %ld, A(3,3) = %ld\n", ackermann(2, 3), ackermann(3, 3));
    return 0;
}
