/* Course: CSC165 Discrete Structures
 * Unit 5.1: Generalized Permutations and Combinations
 * Permutations with repetition n^r, combinations with repetition
 * C(n+r-1, r), permutations of a multiset n!/(n1! n2! ...), and
 * distributing objects into boxes; a brute-force count confirms one.
 * Build: gcc -Wall -Wextra -std=c11 ds_generalized_permutations_combinations.c -o ds_generalized_permutations_combinations
 * Run:   ./ds_generalized_permutations_combinations        (no input)
 */
#include <stdio.h>
#include <string.h>

typedef unsigned long long u64;

u64 fact(int n) { u64 f = 1; for (int i = 2; i <= n; i++) f *= (u64)i; return f; }
u64 C(int n, int r) {
    u64 c = 1;
    for (int i = 1; i <= r; i++) c = c * (u64)(n - r + i) / (u64)i;
    return c;
}

int main(void) {
    printf("Strings of length 5 over 26 letters (repetition allowed): 26^5 = %llu\n",
           26ULL * 26 * 26 * 26 * 26);

    /* r-combinations with repetition from n types: C(n+r-1, r) */
    printf("Ways to pick 6 cookies from 4 kinds: C(4+6-1, 6) = %llu\n", C(9, 6));
    printf("Non-negative solutions of x1+x2+x3 = 11: C(13, 2) = %llu\n", C(13, 2));

    /* Brute-force check of the last one */
    int count = 0;
    for (int a = 0; a <= 11; a++)
        for (int b = 0; a + b <= 11; b++) count++;   /* c = 11 - a - b is determined */
    printf("  brute force count = %d\n", count);

    /* Permutations with indistinguishable objects */
    const char *word = "SUCCESS";
    int freq[26] = {0}, n = (int)strlen(word);
    for (int i = 0; i < n; i++) freq[word[i] - 'A']++;
    u64 perms = fact(n);
    printf("\nArrangements of \"%s\" = %d!", word, n);
    for (int i = 0; i < 26; i++)
        if (freq[i] > 1) { printf(" / %d!", freq[i]); perms /= fact(freq[i]); }
    printf(" = %llu\n", perms);

    /* Distinguishable objects into distinguishable boxes:
     * 52 cards into 4 hands of 5 cards: 52!/(5!5!5!5!32!) computed as a product of C's */
    u64 hands = C(52, 5);
    printf("Dealing 5 cards to each of 4 players: C(52,5)*C(47,5)*C(42,5)*C(37,5)\n");
    printf("  = %llu * %llu * %llu * %llu (too large for 64 bits combined)\n",
           hands, C(47, 5), C(42, 5), C(37, 5));

    /* Indistinguishable objects into distinguishable boxes */
    printf("10 identical balls into 8 distinct bins: C(17, 10) = %llu\n", C(17, 10));
    return 0;
}
