/* Course: CSC165 Discrete Structures
 * Unit 6.3: Trees - Introduction and Applications, Tree Traversals
 * An ordered rooted tree (any number of children) traversed in
 * preorder, inorder and postorder; levels, height, leaves, and the
 * m-ary tree count formulas; plus an expression tree in prefix,
 * infix and postfix (Polish) notation.
 * Build: gcc -Wall -Wextra -std=c11 ds_tree_traversals.c -o ds_tree_traversals
 * Run:   ./ds_tree_traversals        (no input)
 */
#include <stdio.h>

#define N 13
#define MAXC 4

/* Rosen's tree: a has children b c d; b: e f; d: g h i... */
const char label[N] = {'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm'};
int child[N][MAXC], nchild[N];

void addChild(int p, int c) { child[p][nchild[p]++] = c; }

void preorder(int v)  { printf("%c ", label[v]); for (int i = 0; i < nchild[v]; i++) preorder(child[v][i]); }
void postorder(int v) { for (int i = 0; i < nchild[v]; i++) postorder(child[v][i]); printf("%c ", label[v]); }
void inorder(int v) {               /* first subtree, root, then the remaining subtrees */
    if (nchild[v] == 0) { printf("%c ", label[v]); return; }
    inorder(child[v][0]);
    printf("%c ", label[v]);
    for (int i = 1; i < nchild[v]; i++) inorder(child[v][i]);
}

int height(int v, int depth, int level[]) {
    level[v] = depth;
    int h = depth;
    for (int i = 0; i < nchild[v]; i++) {
        int t = height(child[v][i], depth + 1, level);
        if (t > h) h = t;
    }
    return h;
}

/* Expression tree for ((x + y) ^ 2) + ((x - 4) / 3) as a binary tree in arrays */
const char *etok[] = {"+", "^", "/", "+", "2", "-", "3", "x", "y", "x", "4"};
int el[] = {1, 3, 5, 7, -1, 9, -1, -1, -1, -1, -1};
int er[] = {2, 4, 6, 8, -1, 10, -1, -1, -1, -1, -1};

void prefix(int v)  { if (v < 0) return; printf("%s ", etok[v]); prefix(el[v]); prefix(er[v]); }
void postfix(int v) { if (v < 0) return; postfix(el[v]); postfix(er[v]); printf("%s ", etok[v]); }
void infix(int v) {
    if (v < 0) return;
    if (el[v] >= 0) printf("(");
    infix(el[v]); printf("%s", etok[v]); infix(er[v]);
    if (el[v] >= 0) printf(")");
}

int main(void) {
    addChild(0, 1); addChild(0, 2); addChild(0, 3);
    addChild(1, 4); addChild(1, 5);
    addChild(3, 6); addChild(3, 7); addChild(3, 8);
    addChild(4, 9); addChild(4, 10);
    addChild(6, 11); addChild(6, 12);

    printf("Preorder : "); preorder(0);  printf("\n");
    printf("Inorder  : "); inorder(0);   printf("\n");
    printf("Postorder: "); postorder(0); printf("\n");

    int level[N], leaves = 0, internal = 0, edges = 0;
    int h = height(0, 0, level);
    for (int v = 0; v < N; v++) {
        if (nchild[v] == 0) leaves++; else internal++;
        edges += nchild[v];
    }
    printf("Height = %d, leaves = %d, internal = %d, edges = %d (= n - 1 = %d)\n", h, leaves, internal, edges, N - 1);
    printf("Levels:");
    for (int v = 0; v < N; v++) printf(" %c:%d", label[v], level[v]);
    printf("\n");

    int m = 3, i = 100;
    printf("A full %d-ary tree with %d internal vertices has n = mi+1 = %d vertices and l = (m-1)i+1 = %d leaves\n",
           m, i, m * i + 1, (m - 1) * i + 1);

    printf("\nExpression tree for ((x+y)^2)+((x-4)/3):\n");
    printf("  prefix : "); prefix(0);  printf("\n");
    printf("  infix  : "); infix(0);   printf("\n");
    printf("  postfix: "); postfix(0); printf("\n");
    return 0;
}
