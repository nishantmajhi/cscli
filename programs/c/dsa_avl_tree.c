/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.3: AVL Tree and Balancing Algorithm
 * A height-balanced BST: after each insertion/deletion the balance
 * factor height(left) - height(right) must be -1, 0 or +1; otherwise
 * LL, RR, LR or RL rotations restore balance. Prints each rotation.
 * Build: gcc -Wall -Wextra -std=c11 dsa_avl_tree.c -o dsa_avl_tree
 * Run:   ./dsa_avl_tree        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node { int key, height; struct Node *left, *right; } Node;

int h(const Node *n) { return n ? n->height : 0; }     /* leaf has height 1 here */
int max(int a, int b) { return a > b ? a : b; }
void update(Node *n) { n->height = 1 + max(h(n->left), h(n->right)); }
int balance(const Node *n) { return n ? h(n->left) - h(n->right) : 0; }

Node *rotateRight(Node *y) {      /*      y          x       */
    Node *x = y->left;            /*     / \        / \      */
    y->left = x->right;           /*    x   C  ->  A   y     */
    x->right = y;                 /*   / \            / \    */
    update(y);                    /*  A   B          B   C   */
    update(x);
    return x;
}

Node *rotateLeft(Node *x) {
    Node *y = x->right;
    x->right = y->left;
    y->left = x;
    update(x);
    update(y);
    return y;
}

Node *rebalance(Node *n) {
    update(n);
    int b = balance(n);
    if (b > 1) {
        if (balance(n->left) < 0) {
            printf("    LR rotation at %d\n", n->key);
            n->left = rotateLeft(n->left);
        } else printf("    LL rotation (single right) at %d\n", n->key);
        return rotateRight(n);
    }
    if (b < -1) {
        if (balance(n->right) > 0) {
            printf("    RL rotation at %d\n", n->key);
            n->right = rotateRight(n->right);
        } else printf("    RR rotation (single left) at %d\n", n->key);
        return rotateLeft(n);
    }
    return n;
}

Node *insert(Node *n, int key) {
    if (!n) {
        n = malloc(sizeof *n);
        n->key = key; n->height = 1; n->left = n->right = NULL;
        return n;
    }
    if (key < n->key) n->left = insert(n->left, key);
    else if (key > n->key) n->right = insert(n->right, key);
    else return n;
    return rebalance(n);                 /* fix balance on the way back up */
}

Node *delete(Node *n, int key) {
    if (!n) return NULL;
    if (key < n->key) n->left = delete(n->left, key);
    else if (key > n->key) n->right = delete(n->right, key);
    else {
        if (!n->left || !n->right) {
            Node *child = n->left ? n->left : n->right;
            free(n);
            return child;
        }
        Node *s = n->right;
        while (s->left) s = s->left;      /* inorder successor */
        n->key = s->key;
        n->right = delete(n->right, s->key);
    }
    return rebalance(n);
}

void printTree(const Node *t, int depth) {
    if (!t) return;
    printTree(t->right, depth + 1);
    printf("%*s%d(bf=%d)\n", depth * 8, "", t->key, balance(t));
    printTree(t->left, depth + 1);
}

void preorder(const Node *t) { if (t) { printf("%d ", t->key); preorder(t->left); preorder(t->right); } }
void freeTree(Node *t) { if (t) { freeTree(t->left); freeTree(t->right); free(t); } }

int main(void) {
    int keys[] = {10, 20, 30, 40, 50, 25, 5, 4, 8, 7};
    Node *root = NULL;
    for (int i = 0; i < 10; i++) {
        printf("insert %d\n", keys[i]);
        root = insert(root, keys[i]);
    }
    printf("\nAVL tree (root on the left), height %d for 10 keys:\n", h(root));
    printTree(root, 0);
    printf("Preorder: "); preorder(root); printf("\n\n");

    int del[] = {40, 50, 30};
    for (int i = 0; i < 3; i++) {
        printf("delete %d\n", del[i]);
        root = delete(root, del[i]);
    }
    printf("\nAfter deletions:\n");
    printTree(root, 0);
    printf("Preorder: "); preorder(root); printf("\n");
    freeTree(root);
    return 0;
}
