/* Course: CSC211 Data Structures and Algorithms
 * Unit 8.1: Concept and Definitions, Basic Operations in Binary Tree,
 * Tree Height, Level and Depth
 * Builds a binary tree from a level-order array, then: preorder,
 * inorder, postorder (recursive), level-order (queue), iterative inorder
 * (stack), height, depth of each node, counts of nodes/leaves, mirror.
 * Build: gcc -Wall -Wextra -std=c11 dsa_binary_tree.c -o dsa_binary_tree
 * Run:   ./dsa_binary_tree        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node { char data; struct Node *left, *right; } Node;

Node *newNode(char c) {
    Node *n = malloc(sizeof *n);
    n->data = c;
    n->left = n->right = NULL;
    return n;
}

/* level-order array: children of index i are 2i+1 and 2i+2; '-' means no node */
Node *build(const char *a, int n, int i) {
    if (i >= n || a[i] == '-') return NULL;
    Node *t = newNode(a[i]);
    t->left = build(a, n, 2 * i + 1);
    t->right = build(a, n, 2 * i + 2);
    return t;
}

void preorder(const Node *t)  { if (t) { printf("%c ", t->data); preorder(t->left); preorder(t->right); } }
void inorder(const Node *t)   { if (t) { inorder(t->left); printf("%c ", t->data); inorder(t->right); } }
void postorder(const Node *t) { if (t) { postorder(t->left); postorder(t->right); printf("%c ", t->data); } }

void levelOrder(Node *t) {
    Node *queue[64];
    int head = 0, tail = 0;
    if (t) queue[tail++] = t;
    while (head < tail) {
        Node *n = queue[head++];
        printf("%c ", n->data);
        if (n->left) queue[tail++] = n->left;
        if (n->right) queue[tail++] = n->right;
    }
}

void inorderIterative(Node *t) {
    Node *stack[64];
    int top = -1;
    while (t || top >= 0) {
        while (t) { stack[++top] = t; t = t->left; }   /* go as far left as possible */
        t = stack[top--];
        printf("%c ", t->data);
        t = t->right;
    }
}

int height(const Node *t) {        /* height of an empty tree = -1, a leaf = 0 */
    if (!t) return -1;
    int l = height(t->left), r = height(t->right);
    return 1 + (l > r ? l : r);
}

int countNodes(const Node *t)  { return t ? 1 + countNodes(t->left) + countNodes(t->right) : 0; }
int countLeaves(const Node *t) { return !t ? 0 : (!t->left && !t->right) ? 1 : countLeaves(t->left) + countLeaves(t->right); }

void printDepths(const Node *t, int depth) {
    if (!t) return;
    printf("%c:%d ", t->data, depth);
    printDepths(t->left, depth + 1);
    printDepths(t->right, depth + 1);
}

void mirror(Node *t) {
    if (!t) return;
    Node *tmp = t->left; t->left = t->right; t->right = tmp;
    mirror(t->left);
    mirror(t->right);
}

void freeTree(Node *t) { if (t) { freeTree(t->left); freeTree(t->right); free(t); } }

int main(void) {
    /*          A
     *        /   \
     *       B     C
     *      / \     \
     *     D   E     F
     *        /     /
     *       G     H          */
    const char a[] = "ABCDE-F---G--H-";
    Node *root = build(a, 15, 0);
    printf("Preorder   : "); preorder(root);  printf("\n");
    printf("Inorder    : "); inorder(root);   printf("\n");
    printf("Postorder  : "); postorder(root); printf("\n");
    printf("Level order: "); levelOrder(root); printf("\n");
    printf("Inorder (iterative, stack): "); inorderIterative(root); printf("\n");
    printf("Height = %d, nodes = %d, leaves = %d, internal = %d\n", height(root),
           countNodes(root), countLeaves(root), countNodes(root) - countLeaves(root));
    printf("Depth (level) of each node: "); printDepths(root, 0); printf("\n");
    mirror(root);
    printf("Inorder of mirror image: "); inorder(root); printf("\n");
    freeTree(root);
    return 0;
}
