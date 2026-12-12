/* Course: CSC165 Discrete Structures
 * Unit 2.1: Integers and Division, Integers and Algorithms
 * Division algorithm a = dq + r (0 <= r < d, also for negative a),
 * base-b expansion of an integer, and the binary addition algorithm.
 * Build: gcc -Wall -Wextra -std=c11 ds_division_base_expansion.c -o ds_division_base_expansion
 * Run:   ./ds_division_base_expansion        (no input)
 */
#include <stdio.h>

/* Mathematical div and mod: remainder is always non-negative */
void divMod(long a, long d, long *q, long *r) {
    *q = a / d;
    *r = a % d;
    if (*r < 0) { *r += d; *q -= 1; }   /* C truncates toward zero; fix it */
}

/* Base-b expansion: repeatedly divide by b and collect remainders */
void baseExpansion(long n, int b) {
    char digits[64];
    const char *sym = "0123456789ABCDEF";
    int k = 0;
    do {
        digits[k++] = sym[n % b];
        n /= b;
    } while (n > 0);
    while (k > 0) putchar(digits[--k]);
}

/* Add two binary numbers given as bit arrays (least significant bit first) */
int binaryAdd(const int a[], const int b[], int n, int s[]) {
    int carry = 0;
    for (int j = 0; j < n; j++) {
        int t = a[j] + b[j] + carry;
        s[j] = t % 2;
        carry = t / 2;
    }
    s[n] = carry;
    return n + 1;
}

int main(void) {
    long pairs[][2] = {{101, 11}, {-11, 3}, {-101, 7}, {2024, 13}};
    for (int i = 0; i < 4; i++) {
        long q, r;
        divMod(pairs[i][0], pairs[i][1], &q, &r);
        printf("%5ld = %3ld * %4ld + %ld   (%ld div %ld = %ld, %ld mod %ld = %ld)\n",
               pairs[i][0], pairs[i][1], q, r, pairs[i][0], pairs[i][1], q,
               pairs[i][0], pairs[i][1], r);
    }

    printf("\n12345 in base 2 : "); baseExpansion(12345, 2);
    printf("\n12345 in base 8 : "); baseExpansion(12345, 8);
    printf("\n12345 in base 16: "); baseExpansion(12345, 16);
    printf("\n241 in base 3   : "); baseExpansion(241, 3);
    printf("\n");

    int a[] = {0, 1, 1, 1}, b[] = {1, 1, 0, 1}, s[5];   /* 1110 and 1011, LSB first */
    int len = binaryAdd(a, b, 4, s);
    printf("\nBinary addition 1110 + 1011 = ");
    for (int j = len - 1; j >= 0; j--) printf("%d", s[j]);
    printf("  (14 + 11 = 25)\n");
    return 0;
}
