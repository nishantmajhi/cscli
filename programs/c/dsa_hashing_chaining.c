/* Course: CSC211 Data Structures and Algorithms
 * Unit 7.3: Hashing - Hash Function and Hash Tables, Collision
 * Resolution by Separate Chaining
 * Each slot holds a linked list of keys that hash there. Uses the
 * division method h(k) = k mod m for integers and a polynomial string
 * hash for names; supports insert, search and delete.
 * Build: gcc -Wall -Wextra -std=c11 dsa_hashing_chaining.c -o dsa_hashing_chaining
 * Run:   ./dsa_hashing_chaining        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define M 7

typedef struct Node { int key; char value[16]; struct Node *next; } Node;
Node *table[M];

int hash(int key) { return key % M; }          /* division method */

unsigned stringHash(const char *s) {           /* h = h*31 + c, then mod m */
    unsigned h = 0;
    while (*s) h = h * 31 + (unsigned char)*s++;
    return h % M;
}

void insert(int key, const char *value) {
    int h = hash(key);
    for (Node *p = table[h]; p; p = p->next)
        if (p->key == key) { strcpy(p->value, value); return; }   /* update */
    Node *n = malloc(sizeof *n);
    n->key = key;
    strcpy(n->value, value);
    n->next = table[h];                        /* insert at head of chain */
    table[h] = n;
}

Node *search(int key, int *probes) {
    *probes = 0;
    for (Node *p = table[hash(key)]; p; p = p->next) {
        (*probes)++;
        if (p->key == key) return p;
    }
    return NULL;
}

int delete(int key) {
    Node **pp = &table[hash(key)];
    while (*pp && (*pp)->key != key) pp = &(*pp)->next;
    if (!*pp) return 0;
    Node *t = *pp;
    *pp = t->next;
    free(t);
    return 1;
}

void show(void) {
    for (int i = 0; i < M; i++) {
        printf("  [%d]", i);
        for (Node *p = table[i]; p; p = p->next) printf(" -> %d(%s)", p->key, p->value);
        printf("\n");
    }
}

int main(void) {
    int keys[] = {50, 700, 76, 85, 92, 73, 101, 15};
    const char *vals[] = {"Ram", "Sita", "Hari", "Gita", "Mina", "Kiran", "Asha", "Bina"};
    for (int i = 0; i < 8; i++) {
        insert(keys[i], vals[i]);
        printf("insert %3d -> h = %3d mod %d = %d\n", keys[i], keys[i], M, hash(keys[i]));
    }
    printf("Hash table (load factor %.2f):\n", 8.0 / M);
    show();

    int probes;
    Node *f = search(85, &probes);
    printf("search 85: %s after %d probe(s)\n", f ? f->value : "not found", probes);
    f = search(99, &probes);
    printf("search 99: %s after %d probe(s)\n", f ? f->value : "not found", probes);
    printf("delete 92: %s\n", delete(92) ? "done" : "absent");
    show();

    const char *names[] = {"apple", "banana", "cherry", "date"};
    printf("String hash h(s) = (sum s[i]*31^(n-1-i)) mod %d:", M);
    for (int i = 0; i < 4; i++) printf(" %s->%u", names[i], stringHash(names[i]));
    printf("\n");

    for (int i = 0; i < M; i++) while (table[i]) { Node *t = table[i]; table[i] = t->next; free(t); }
    return 0;
}
