/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Error correction: Hamming code
 * Encodes data bits with even-parity check bits at positions 1, 2, 4, 8...
 * The receiver recomputes the parities; the syndrome gives the position of
 * a single-bit error, which is then corrected.
 * Build: gcc -Wall -Wextra -std=c11 cn_hamming_code.c -o cn_hamming_code
 * Run:   ./cn_hamming_code [data-bits] [error-position]   (default 1011001 5)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX 64

static int is_pow2(int x) { return (x & (x - 1)) == 0; }

static void print_code(const char *label, const int *code, int n) {
    printf("%-22s", label);
    for (int i = 1; i <= n; i++) printf("%d", code[i]);
    printf("\n");
}

int main(int argc, char *argv[]) {
    const char *data = argc > 1 ? argv[1] : "1011001";
    int err_pos = argc > 2 ? atoi(argv[2]) : 5;
    int m = (int)strlen(data);

    int r = 0;
    while ((1 << r) < m + r + 1) r++;        /* 2^r >= m + r + 1 */
    int n = m + r;
    if (n >= MAX) { printf("data too long\n"); return 1; }

    int code[MAX] = {0};
    /* place data bits in the non-power-of-two positions (1-based) */
    for (int i = 1, k = 0; i <= n; i++)
        if (!is_pow2(i)) code[i] = data[k++] - '0';

    /* parity bit p covers every position whose index has bit p set */
    for (int p = 1; p <= n; p <<= 1) {
        int parity = 0;
        for (int i = 1; i <= n; i++)
            if ((i & p) && i != p) parity ^= code[i];
        code[p] = parity;                    /* even parity */
    }
    printf("Data bits: %s  (m = %d, r = %d parity bits, n = %d)\n", data, m, r, n);
    print_code("Hamming codeword:", code, n);

    if (err_pos >= 1 && err_pos <= n) {
        code[err_pos] ^= 1;
        printf("Flipping bit at position %d during transmission\n", err_pos);
    }
    print_code("Received:", code, n);

    int syndrome = 0;
    for (int p = 1; p <= n; p <<= 1) {
        int parity = 0;
        for (int i = 1; i <= n; i++)
            if (i & p) parity ^= code[i];
        if (parity) syndrome |= p;           /* failed check contributes its weight */
    }
    if (syndrome == 0) {
        printf("Syndrome = 0: no error\n");
    } else {
        printf("Syndrome = %d: error at position %d, correcting\n", syndrome, syndrome);
        if (syndrome <= n) code[syndrome] ^= 1;
        print_code("Corrected:", code, n);
    }
    printf("Extracted data:       ");
    for (int i = 1; i <= n; i++)
        if (!is_pow2(i)) printf("%d", code[i]);
    printf("\n");
    return 0;
}
