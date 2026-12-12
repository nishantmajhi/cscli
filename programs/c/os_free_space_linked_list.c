/* Course: CSC264 Operating Systems
 * Unit 5: File Management - Free space management: linked list (and grouping)
 * Free blocks are linked together: each free block stores the number of the
 * next free block, and the superblock stores the head. Allocation takes the
 * head; freeing pushes the block onto the front. Also shows the grouping
 * variant where one block holds the numbers of several free blocks.
 * Build: gcc -Wall -Wextra -std=c11 os_free_space_linked_list.c -o os_free_space_linked_list
 * Run:   ./os_free_space_linked_list
 */
#include <stdio.h>

#define BLOCKS 20
#define NIL -1

static int next_free[BLOCKS];       /* pointer stored in each free block */
static int head = NIL;              /* kept in the superblock */

static void free_block(int b) { next_free[b] = head; head = b; }

static int alloc_block(void) {
    int b = head;
    if (b != NIL) head = next_free[b];
    return b;
}

static void show(void) {
    printf("Free list: head");
    for (int b = head; b != NIL; b = next_free[b]) printf(" -> %d", b);
    printf(" -> NIL\n");
}

int main(void) {
    int initially_free[] = {17, 13, 12, 9, 8, 5, 3, 2};
    for (int i = 0; i < 8; i++) free_block(initially_free[i]);
    show();

    int a = alloc_block(), b = alloc_block();
    printf("Allocated blocks %d and %d\n", a, b);
    show();
    free_block(14);
    printf("Freed block 14\n");
    show();

    /* grouping: first free block stores up to n free block numbers */
    int list[BLOCKS], n = 0;
    for (int x = head; x != NIL; x = next_free[x]) list[n++] = x;
    printf("\nGrouping (n = 3 entries per block):\n");
    for (int i = 0; i < n; i += 3) {
        printf("  index block %d holds:", list[i]);
        for (int k = i + 1; k < i + 3 && k < n; k++) printf(" %d", list[k]);
        printf("%s\n", i + 3 < n ? "  + pointer to next group" : "  (last group)");
    }
    return 0;
}
