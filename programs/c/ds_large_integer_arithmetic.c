/* Course: CSC165 Discrete Structures
 * Unit 2.1: Computer Arithmetic with Large Integers
 * (1) Adds and multiplies huge integers digit by digit as strings.
 * (2) Uses the Chinese Remainder Theorem to represent integers by their
 *     residues and do arithmetic on the small residues instead.
 * Build: gcc -Wall -Wextra -std=c11 ds_large_integer_arithmetic.c -o ds_large_integer_arithmetic
 * Run:   ./ds_large_integer_arithmetic        (no input)
 */
#include <stdio.h>
#include <string.h>

#define MAXD 200

void bigAdd(const char *a, const char *b, char *res) {
    int i = (int)strlen(a) - 1, j = (int)strlen(b) - 1, k = 0, carry = 0;
    char tmp[MAXD];
    while (i >= 0 || j >= 0 || carry) {
        int s = carry + (i >= 0 ? a[i--] - '0' : 0) + (j >= 0 ? b[j--] - '0' : 0);
        tmp[k++] = (char)('0' + s % 10);
        carry = s / 10;
    }
    for (int t = 0; t < k; t++) res[t] = tmp[k - 1 - t];
    res[k] = '\0';
}

void bigMul(const char *a, const char *b, char *res) {
    int la = (int)strlen(a), lb = (int)strlen(b), prod[MAXD] = {0};
    for (int i = la - 1; i >= 0; i--)
        for (int j = lb - 1; j >= 0; j--) {
            int p = (a[i] - '0') * (b[j] - '0') + prod[i + j + 1];
            prod[i + j + 1] = p % 10;
            prod[i + j] += p / 10;
        }
    int k = 0, start = 0;
    while (start < la + lb - 1 && prod[start] == 0) start++;   /* skip leading zeros */
    for (int i = start; i < la + lb; i++) res[k++] = (char)('0' + prod[i]);
    res[k] = '\0';
}

/* CRT representation with moduli 99, 98, 97, 95 (pairwise coprime, M = 89403930) */
static const long MOD[4] = {99, 98, 97, 95};

void toResidues(long x, long r[4]) { for (int i = 0; i < 4; i++) r[i] = x % MOD[i]; }

long fromResidues(const long r[4]) {
    long M = 1;
    for (int i = 0; i < 4; i++) M *= MOD[i];
    long x = 0;
    for (int i = 0; i < 4; i++) {
        long Mi = M / MOD[i], y = 1;
        while ((Mi % MOD[i]) * y % MOD[i] != 1) y++;   /* tiny moduli: search inverse */
        x = (x + r[i] * Mi % M * y) % M;
    }
    return x;
}

int main(void) {
    char sum[MAXD], prod[MAXD];
    const char *a = "123456789012345678901234567890";
    const char *b = "987654321098765432109876543210";
    bigAdd(a, b, sum);
    bigMul(a, b, prod);
    printf("a     = %s\nb     = %s\na + b = %s\na * b = %s\n\n", a, b, sum, prod);

    char f[MAXD] = "1", num[8];
    for (int i = 2; i <= 50; i++) {
        snprintf(num, sizeof num, "%d", i);
        bigMul(f, num, prod);
        strcpy(f, prod);
    }
    printf("50! = %s\n\n", f);

    long x = 123684, y = 413456, rx[4], ry[4], rs[4];
    toResidues(x, rx);
    toResidues(y, ry);
    for (int i = 0; i < 4; i++) rs[i] = (rx[i] + ry[i]) % MOD[i];   /* add residue-wise */
    printf("CRT: x=%ld -> (%ld,%ld,%ld,%ld), y=%ld -> (%ld,%ld,%ld,%ld)\n", x, rx[0], rx[1], rx[2], rx[3],
           y, ry[0], ry[1], ry[2], ry[3]);
    printf("     x+y residues (%ld,%ld,%ld,%ld) -> %ld (direct sum %ld)\n", rs[0], rs[1], rs[2], rs[3],
           fromResidues(rs), x + y);
    return 0;
}
