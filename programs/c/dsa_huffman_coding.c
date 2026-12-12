/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.3: Applications of Trees - Huffman Coding
 * Builds the Huffman tree by repeatedly joining the two lightest trees
 * (taken from a min-heap), assigns prefix codes (left = 0, right = 1),
 * encodes a message and decodes it back.
 * Build: gcc -Wall -Wextra -std=c11 dsa_huffman_coding.c -o dsa_huffman_coding
 * Run:   ./dsa_huffman_coding        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct Node { char ch; int freq; struct Node *left, *right; } Node;

Node *heap[256];
int heapSize = 0;

void push(Node *n) {
    int i = heapSize++;
    while (i > 0 && heap[(i - 1) / 2]->freq > n->freq) { heap[i] = heap[(i - 1) / 2]; i = (i - 1) / 2; }
    heap[i] = n;
}

Node *pop(void) {
    Node *top = heap[0], *last = heap[--heapSize];
    int i = 0;
    while (2 * i + 1 < heapSize) {
        int c = 2 * i + 1;
        if (c + 1 < heapSize && heap[c + 1]->freq < heap[c]->freq) c++;
        if (last->freq <= heap[c]->freq) break;
        heap[i] = heap[c];
        i = c;
    }
    heap[i] = last;
    return top;
}

Node *newNode(char ch, int f, Node *l, Node *r) {
    Node *n = malloc(sizeof *n);
    n->ch = ch; n->freq = f; n->left = l; n->right = r;
    return n;
}

char codes[256][32];

void assign(const Node *t, char *buf, int depth) {
    if (!t->left) {                          /* leaf */
        buf[depth] = '\0';
        strcpy(codes[(unsigned char)t->ch], depth ? buf : "0");
        return;
    }
    buf[depth] = '0'; assign(t->left, buf, depth + 1);
    buf[depth] = '1'; assign(t->right, buf, depth + 1);
}

void freeTree(Node *t) { if (t) { freeTree(t->left); freeTree(t->right); free(t); } }

int main(void) {
    const char *msg = "this is an example of a huffman tree";
    int freq[256] = {0};
    for (const char *p = msg; *p; p++) freq[(unsigned char)*p]++;
    for (int c = 0; c < 256; c++) if (freq[c]) push(newNode((char)c, freq[c], NULL, NULL));

    while (heapSize > 1) {                   /* greedy: merge the two smallest */
        Node *a = pop(), *b = pop();
        push(newNode('\0', a->freq + b->freq, a, b));
    }
    Node *root = pop();
    char buf[32];
    assign(root, buf, 0);

    printf("Char  Freq  Code\n");
    int bits = 0;
    for (int c = 0; c < 256; c++)
        if (freq[c]) {
            printf(" '%c'  %4d  %s\n", c, freq[c], codes[c]);
            bits += freq[c] * (int)strlen(codes[c]);
        }

    char encoded[1024] = "";
    for (const char *p = msg; *p; p++) strcat(encoded, codes[(unsigned char)*p]);
    printf("\nMessage: \"%s\"\nEncoded: %s\n", msg, encoded);
    printf("Bits: %d with Huffman vs %zu with 8-bit ASCII\n", bits, 8 * strlen(msg));

    printf("Decoded: \"");
    const Node *t = root;
    for (const char *p = encoded; *p; p++) {
        t = (*p == '0') ? t->left : t->right;   /* walk down until a leaf */
        if (!t->left) { putchar(t->ch); t = root; }
    }
    printf("\"\n");
    freeTree(root);
    return 0;
}
