/* Course: CSC211 Data Structures and Algorithms
 * Unit 5.2-5.3: Singly Linked List - Node Creation, Insertion and
 * Deletion from Beginning, End and Specified Position
 * Also search, count, reverse and freeing the whole list.
 * Build: gcc -Wall -Wextra -std=c11 dsa_singly_linked_list.c -o dsa_singly_linked_list
 * Run:   ./dsa_singly_linked_list        (no input)
 */
#include <stdio.h>
#include <stdlib.h>

typedef struct Node {
    int data;
    struct Node *next;
} Node;

Node *createNode(int x) {
    Node *n = malloc(sizeof *n);
    if (!n) { fprintf(stderr, "out of memory\n"); exit(1); }
    n->data = x;
    n->next = NULL;
    return n;
}

void insertBeginning(Node **head, int x) {
    Node *n = createNode(x);
    n->next = *head;
    *head = n;
}

void insertEnd(Node **head, int x) {
    Node *n = createNode(x);
    if (*head == NULL) { *head = n; return; }
    Node *p = *head;
    while (p->next) p = p->next;            /* walk to the last node */
    p->next = n;
}

void insertAtPosition(Node **head, int pos, int x) {   /* pos 1 = first */
    if (pos == 1) { insertBeginning(head, x); return; }
    Node *p = *head;
    for (int i = 1; p && i < pos - 1; i++) p = p->next;  /* node before pos */
    if (!p) { printf("position %d out of range\n", pos); return; }
    Node *n = createNode(x);
    n->next = p->next;
    p->next = n;
}

void deleteBeginning(Node **head) {
    if (!*head) { printf("list empty\n"); return; }
    Node *t = *head;
    *head = t->next;
    free(t);
}

void deleteEnd(Node **head) {
    if (!*head) { printf("list empty\n"); return; }
    if (!(*head)->next) { free(*head); *head = NULL; return; }
    Node *p = *head;
    while (p->next->next) p = p->next;      /* second last node */
    free(p->next);
    p->next = NULL;
}

void deleteAtPosition(Node **head, int pos) {
    if (!*head) { printf("list empty\n"); return; }
    if (pos == 1) { deleteBeginning(head); return; }
    Node *p = *head;
    for (int i = 1; p->next && i < pos - 1; i++) p = p->next;
    if (!p->next) { printf("position %d out of range\n", pos); return; }
    Node *t = p->next;
    p->next = t->next;                       /* bypass the node */
    free(t);
}

int search(const Node *head, int x) {
    for (int pos = 1; head; head = head->next, pos++) if (head->data == x) return pos;
    return -1;
}

void reverse(Node **head) {
    Node *prev = NULL, *cur = *head;
    while (cur) {
        Node *next = cur->next;
        cur->next = prev;                    /* turn the arrow around */
        prev = cur;
        cur = next;
    }
    *head = prev;
}

void display(const char *msg, const Node *head) {
    int count = 0;
    printf("%-28s ", msg);
    for (; head; head = head->next, count++) printf("%d -> ", head->data);
    printf("NULL  (%d nodes)\n", count);
}

void freeList(Node **head) {
    while (*head) deleteBeginning(head);
}

int main(void) {
    Node *head = NULL;
    insertEnd(&head, 20); insertEnd(&head, 30); insertEnd(&head, 40);
    display("insert 20,30,40 at end:", head);
    insertBeginning(&head, 10);     display("insert 10 at beginning:", head);
    insertAtPosition(&head, 3, 25); display("insert 25 at position 3:", head);
    insertAtPosition(&head, 9, 99);
    deleteBeginning(&head);         display("delete from beginning:", head);
    deleteEnd(&head);               display("delete from end:", head);
    deleteAtPosition(&head, 2);     display("delete at position 2:", head);
    printf("search 30 -> position %d, search 77 -> %d\n", search(head, 30), search(head, 77));
    insertEnd(&head, 50); insertEnd(&head, 60);
    display("before reverse:", head);
    reverse(&head);                 display("after reverse:", head);
    freeList(&head);                display("after freeing:", head);
    return 0;
}
