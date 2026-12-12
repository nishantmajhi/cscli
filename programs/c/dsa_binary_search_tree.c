/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.2: Binary Search Tree - Insertion, Deletion, Traversals, Search
 * Left subtree keys < node < right subtree keys. Deletion handles the
 * three cases: leaf, one child, two children (replace by inorder successor).
 * Build: gcc -Wall -Wextra -std=c11 dsa_binary_search_tree.c -o dsa_binary_search_tree
 * Run:   ./dsa_binary_search_tree        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node { int key; struct Node *left, *right; } Node;

Node *insert(Node *t, int key) {
    if (!t) {
        t = malloc(sizeof *t);
        t->key = key;
        t->left = t->right = NULL;
    } else if (key < t->key) t->left = insert(t->left, key);
    else if (key > t->key) t->right = insert(t->right, key);
    /* equal keys are ignored (no duplicates) */
    return t;
}

Node *search(Node *t, int key, int *steps) {
    *steps = 0;
    while (t && t->key != key) {          /* iterative search */
        (*steps)++;
        t = key < t->key ? t->left : t->right;
    }
    return t;
}

Node *findMin(Node *t) { while (t && t->left) t = t->left; return t; }
Node *findMax(Node *t) { while (t && t->right) t = t->right; return t; }

Node *delete(Node *t, int key) {
    if (!t) return NULL;
    if (key < t->key) t->left = delete(t->left, key);
    else if (key > t->key) t->right = delete(t->right, key);
    else if (t->left && t->right) {        /* two children */
        Node *succ = findMin(t->right);     /* inorder successor */
        t->key = succ->key;
        t->right = delete(t->right, succ->key);
    } else {                               /* zero or one child */
        Node *child = t->left ? t->left : t->right;
        free(t);
        return child;
    }
    return t;
}

void inorder(const Node *t)   { if (t) { inorder(t->left); printf("%d ", t->key); inorder(t->right); } }
void preorder(const Node *t)  { if (t) { printf("%d ", t->key); preorder(t->left); preorder(t->right); } }
void postorder(const Node *t) { if (t) { postorder(t->left); postorder(t->right); printf("%d ", t->key); } }

int height(const Node *t) {
    if (!t) return -1;
    int l = height(t->left), r = height(t->right);
    return 1 + (l > r ? l : r);
}

void printTree(const Node *t, int depth) {      /* sideways: right subtree on top */
    if (!t) return;
    printTree(t->right, depth + 1);
    printf("%*s%d\n", depth * 5, "", t->key);
    printTree(t->left, depth + 1);
}

void freeTree(Node *t) { if (t) { freeTree(t->left); freeTree(t->right); free(t); } }

int main(void) {
    int keys[] = {50, 30, 70, 20, 40, 60, 80, 35, 45, 65};
    Node *root = NULL;
    for (int i = 0; i < 10; i++) root = insert(root, keys[i]);
    printf("BST (rotated 90 degrees, root on the left):\n");
    printTree(root, 0);
    printf("Inorder (sorted): "); inorder(root);   printf("\n");
    printf("Preorder        : "); preorder(root);  printf("\n");
    printf("Postorder       : "); postorder(root); printf("\n");
    printf("Height = %d, min = %d, max = %d\n", height(root), findMin(root)->key, findMax(root)->key);

    int steps;
    int keysToFind[] = {65, 55};
    for (int i = 0; i < 2; i++) {
        Node *f = search(root, keysToFind[i], &steps);   /* call first, then print steps */
        printf("search %d: %s after %d move(s) down the tree\n", keysToFind[i], f ? "found" : "not found", steps);
    }

    root = delete(root, 20); printf("delete 20 (leaf)        : "); inorder(root); printf("\n");
    root = delete(root, 60); printf("delete 60 (one child)   : "); inorder(root); printf("\n");
    root = delete(root, 30); printf("delete 30 (two children): "); inorder(root); printf("\n");
    root = delete(root, 50); printf("delete 50 (the root)    : "); inorder(root); printf("\n");
    printf("New root = %d. Tree now:\n", root->key);
    printTree(root, 0);
    freeTree(root);
    return 0;
}
