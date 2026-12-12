/* Course: CSC211 Data Structures and Algorithms
 * Unit 7.3: Collision Resolution Techniques - Open Addressing
 * Linear probing, quadratic probing and double hashing in a table of
 * size 11; shows the probe sequence of each insertion, clustering, and
 * search/delete with "deleted" markers.
 * Build: gcc -Wall -Wextra -std=c11 dsa_hashing_open_addressing.c -o dsa_hashing_open_addressing
 * Run:   ./dsa_hashing_open_addressing        (no input)
 */
#include <stdio.h>

#define M 11
#define EMPTY -1
#define DELETED -2

enum Method { LINEAR, QUADRATIC, DOUBLE };
const char *methodName[] = {"Linear probing", "Quadratic probing", "Double hashing"};

int h1(int k) { return k % M; }
int h2(int k) { return 7 - (k % 7); }                 /* never 0, and M is prime */

int probe(enum Method m, int k, int i) {              /* i-th probe position */
    switch (m) {
    case LINEAR:    return (h1(k) + i) % M;
    case QUADRATIC: return (h1(k) + i * i) % M;
    default:        return (h1(k) + i * h2(k)) % M;
    }
}

int insert(int t[], enum Method m, int k) {
    printf("  %3d:", k);
    for (int i = 0; i < M; i++) {
        int p = probe(m, k, i);
        printf(" %d", p);
        if (t[p] == EMPTY || t[p] == DELETED) { t[p] = k; printf("  (%d collision%s)\n", i, i == 1 ? "" : "s"); return i; }
    }
    printf("  FAILED: no free slot on the probe sequence\n");
    return -1;
}

int search(const int t[], enum Method m, int k) {
    for (int i = 0; i < M; i++) {
        int p = probe(m, k, i);
        if (t[p] == EMPTY) return -1;                 /* an empty slot ends the search */
        if (t[p] == k) return p;                      /* DELETED slots are skipped over */
    }
    return -1;
}

void show(const int t[]) {
    printf("  table:");
    for (int i = 0; i < M; i++) {
        if (t[i] == EMPTY) printf(" [%d:-]", i);
        else if (t[i] == DELETED) printf(" [%d:del]", i);
        else printf(" [%d:%d]", i, t[i]);
    }
    printf("\n");
}

int main(void) {
    int keys[] = {22, 1, 13, 11, 24, 33, 18, 42, 31};
    for (enum Method m = LINEAR; m <= DOUBLE; m++) {
        int t[M], total = 0;
        for (int i = 0; i < M; i++) t[i] = EMPTY;
        printf("%s (probe sequence per key):\n", methodName[m]);
        for (int i = 0; i < 9; i++) {
            int c = insert(t, m, keys[i]);
            if (c >= 0) total += c;
            else printf("  (quadratic probing reaches only about half the slots, so insertion can\n"
                        "   fail while slots are free: keep the load factor below 0.5)\n");
        }
        show(t);
        printf("  total collisions: %d\n", total);
        int key = search(t, m, 31) >= 0 ? 31 : 42;   /* a key whose search passes 24's slot */
        printf("  search %d -> slot %d\n", key, search(t, m, key));
        t[search(t, m, 24)] = DELETED;                /* lazy deletion */
        printf("  delete 24; search %d -> slot %d (searches skip 'del' markers instead of stopping)\n", key, search(t, m, key));
        show(t);
        printf("\n");
    }
    return 0;
}
