/* Course: CSC211 Data Structures and Algorithms
 * Unit 5.2-5.3: Circular Linked List
 * The last node points back to the first. Keeping a pointer to the LAST
 * node gives O(1) insertion at both beginning and end. Includes deletion
 * and the Josephus problem as an application.
 * Build: gcc -Wall -Wextra -std=c11 dsa_circular_linked_list.c -o dsa_circular_linked_list
 * Run:   ./dsa_circular_linked_list        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node { int data; struct Node *next; } Node;

Node *createNode(int x) {
    Node *n = malloc(sizeof *n);
    if (!n) exit(1);
    n->data = x;
    n->next = n;              /* a single node points to itself */
    return n;
}

void insertBeginning(Node **last, int x) {
    Node *n = createNode(x);
    if (*last) { n->next = (*last)->next; (*last)->next = n; }
    else *last = n;
}

void insertEnd(Node **last, int x) {
    insertBeginning(last, x);
    *last = (*last)->next;    /* the new first node becomes the last */
}

void deleteBeginning(Node **last) {
    if (!*last) { printf("list empty\n"); return; }
    Node *first = (*last)->next;
    if (first == *last) *last = NULL;
    else (*last)->next = first->next;
    free(first);
}

void deleteEnd(Node **last) {
    if (!*last) { printf("list empty\n"); return; }
    Node *p = (*last)->next;
    if (p == *last) { free(p); *last = NULL; return; }
    while (p->next != *last) p = p->next;   /* node before last */
    p->next = (*last)->next;
    free(*last);
    *last = p;
}

void deleteValue(Node **last, int x) {
    if (!*last) return;
    Node *prev = *last, *cur = (*last)->next;
    do {
        if (cur->data == x) {
            if (cur == prev) { free(cur); *last = NULL; return; }   /* only node */
            prev->next = cur->next;
            if (cur == *last) *last = prev;
            free(cur);
            return;
        }
        prev = cur;
        cur = cur->next;
    } while (prev != *last);
    printf("%d not found\n", x);
}

void display(const char *msg, Node *last) {
    printf("%-24s ", msg);
    if (!last) { printf("(empty)\n"); return; }
    Node *p = last->next;
    do { printf("%d -> ", p->data); p = p->next; } while (p != last->next);   /* stop after one lap */
    printf("(back to %d)\n", last->next->data);
}

int main(void) {
    Node *last = NULL;
    insertEnd(&last, 20); insertEnd(&last, 30); insertBeginning(&last, 10); insertEnd(&last, 40);
    display("10 20 30 40:", last);
    deleteBeginning(&last); display("delete beginning:", last);
    deleteEnd(&last);       display("delete end:", last);
    deleteValue(&last, 30); display("delete 30:", last);
    deleteValue(&last, 99);
    deleteValue(&last, 20); display("delete 20:", last);

    /* Josephus: n people in a circle, every k-th is eliminated */
    int n = 7, k = 3;
    for (int i = 1; i <= n; i++) insertEnd(&last, i);
    printf("\nJosephus n=%d, k=%d: elimination order ", n, k);
    Node *prev = last;
    while (prev->next != prev) {
        for (int i = 1; i < k; i++) prev = prev->next;
        Node *out = prev->next;
        printf("%d ", out->data);
        prev->next = out->next;
        free(out);
    }
    printf("-> survivor %d\n", prev->data);
    free(prev);
    return 0;
}
