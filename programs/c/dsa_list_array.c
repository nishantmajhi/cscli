/* Course: CSC211 Data Structures and Algorithms
 * Unit 5.1: List as an ADT, Array Implementation of Lists
 * A sequential list stored in an array: insert/delete at any position
 * (shifting elements), search, update and traversal.
 * Build: gcc -Wall -Wextra -std=c11 dsa_list_array.c -o dsa_list_array
 * Run:   ./dsa_list_array        (no input)
 */
#include <stdio.h>

#define MAX 10

typedef struct { int items[MAX]; int size; } List;

int insertAt(List *l, int pos, int x) {          /* pos is 0-based */
    if (l->size == MAX) { printf("  list full\n"); return 0; }
    if (pos < 0 || pos > l->size) { printf("  invalid position %d\n", pos); return 0; }
    for (int i = l->size; i > pos; i--) l->items[i] = l->items[i - 1];   /* shift right */
    l->items[pos] = x;
    l->size++;
    return 1;
}

int deleteAt(List *l, int pos, int *x) {
    if (pos < 0 || pos >= l->size) { printf("  invalid position %d\n", pos); return 0; }
    *x = l->items[pos];
    for (int i = pos; i < l->size - 1; i++) l->items[i] = l->items[i + 1];  /* shift left */
    l->size--;
    return 1;
}

int search(const List *l, int x) {
    for (int i = 0; i < l->size; i++) if (l->items[i] == x) return i;
    return -1;
}

void show(const char *msg, const List *l) {
    printf("%-26s [", msg);
    for (int i = 0; i < l->size; i++) printf(i ? ", %d" : "%d", l->items[i]);
    printf("] size=%d\n", l->size);
}

int main(void) {
    List l = {{0}, 0};
    int x;
    insertAt(&l, 0, 10); insertAt(&l, 1, 30); insertAt(&l, 2, 40);
    show("after inserts:", &l);
    insertAt(&l, 1, 20);  show("insert 20 at pos 1:", &l);
    insertAt(&l, 0, 5);   show("insert 5 at beginning:", &l);
    insertAt(&l, l.size, 50); show("insert 50 at end:", &l);
    deleteAt(&l, 2, &x);  printf("deleted %d from pos 2\n", x); show("", &l);
    deleteAt(&l, 0, &x);  printf("deleted %d from beginning\n", x); show("", &l);
    printf("search 40 -> index %d, search 99 -> index %d\n", search(&l, 40), search(&l, 99));
    l.items[search(&l, 30)] = 33; show("update 30 to 33:", &l);
    insertAt(&l, 9, 1);
    return 0;
}
