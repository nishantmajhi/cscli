/* Course: CSC211 Data Structures and Algorithms
 * Unit 5.2-5.3: Doubly Linked List - insertion and deletion at the
 * beginning, end and a specified position; forward and backward traversal.
 * Build: gcc -Wall -Wextra -std=c11 dsa_doubly_linked_list.c -o dsa_doubly_linked_list
 * Run:   ./dsa_doubly_linked_list        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node {
    int data;
    struct Node *prev, *next;
} Node;

Node *head = NULL, *tail = NULL;

Node *createNode(int x) {
    Node *n = malloc(sizeof *n);
    if (!n) exit(1);
    n->data = x;
    n->prev = n->next = NULL;
    return n;
}

void insertBeginning(int x) {
    Node *n = createNode(x);
    n->next = head;
    if (head) head->prev = n; else tail = n;
    head = n;
}

void insertEnd(int x) {
    Node *n = createNode(x);
    n->prev = tail;
    if (tail) tail->next = n; else head = n;
    tail = n;
}

void insertAtPosition(int pos, int x) {      /* pos 1 = first */
    if (pos == 1 || !head) { insertBeginning(x); return; }
    Node *p = head;
    for (int i = 1; p && i < pos - 1; i++) p = p->next;
    if (!p) { printf("position %d out of range\n", pos); return; }
    if (!p->next) { insertEnd(x); return; }
    Node *n = createNode(x);
    n->prev = p;              /* four links change */
    n->next = p->next;
    p->next->prev = n;
    p->next = n;
}

void removeNode(Node *t) {
    if (t->prev) t->prev->next = t->next; else head = t->next;
    if (t->next) t->next->prev = t->prev; else tail = t->prev;
    free(t);
}

void deleteBeginning(void) { if (head) removeNode(head); else printf("list empty\n"); }
void deleteEnd(void)       { if (tail) removeNode(tail); else printf("list empty\n"); }   /* O(1) thanks to prev */

void deleteAtPosition(int pos) {
    Node *p = head;
    for (int i = 1; p && i < pos; i++) p = p->next;
    if (!p) { printf("position %d out of range\n", pos); return; }
    removeNode(p);
}

void display(const char *msg) {
    printf("%-26s forward: ", msg);
    for (Node *p = head; p; p = p->next) printf("%d ", p->data);
    printf("| backward: ");
    for (Node *p = tail; p; p = p->prev) printf("%d ", p->data);
    printf("\n");
}

int main(void) {
    insertEnd(20); insertEnd(30); insertBeginning(10);
    display("10, 20, 30:");
    insertAtPosition(3, 25); display("insert 25 at position 3:");
    insertAtPosition(5, 40); display("insert 40 at position 5:");
    deleteBeginning();       display("delete beginning:");
    deleteEnd();             display("delete end:");
    deleteAtPosition(2);     display("delete position 2:");
    deleteAtPosition(7);
    while (head) deleteBeginning();
    display("after deleting all:");
    return 0;
}
