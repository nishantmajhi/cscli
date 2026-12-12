/* Course: CSC264 Operating Systems
 * Unit 5: File Management - Linked list allocation using a table in memory (FAT)
 * The "next block" pointers are moved out of the data blocks into a File
 * Allocation Table kept in memory, so following a chain needs no disk reads.
 * Build: gcc -Wall -Wextra -std=c11 os_file_allocation_fat.c -o os_file_allocation_fat
 * Run:   ./os_file_allocation_fat
 */
#include <stdio.h>

#define BLOCKS 16
#define FREE 0
#define EOC -1          /* end of chain */

static int fat[BLOCKS]; /* fat[b] = next block of the file, FREE or EOC */

static int allocate(int nblocks) {
    int first = EOC, prev = EOC;
    for (int b = 2; b < BLOCKS && nblocks > 0; b++) {  /* blocks 0,1 reserved */
        if (fat[b] != FREE) continue;
        fat[b] = EOC;
        if (prev == EOC) first = b; else fat[prev] = b;
        prev = b;
        nblocks--;
    }
    return first;
}

static void print_chain(const char *name, int start) {
    printf("%-6s start=%2d chain: ", name, start);
    for (int b = start; b != EOC; b = fat[b]) printf("%d ", b);
    printf("\n");
}

int main(void) {
    fat[0] = fat[1] = EOC;          /* reserved */
    int a = allocate(4);
    int b = allocate(3);
    int c = allocate(5);
    print_chain("A", a);
    print_chain("B", b);
    print_chain("C", c);

    /* delete B: walk the chain and mark entries FREE */
    for (int x = b, nx; x != EOC; x = nx) { nx = fat[x]; fat[x] = FREE; }
    int d = allocate(5);            /* reuses B's blocks, then later free ones */
    printf("After deleting B and creating D (5 blocks):\n");
    print_chain("D", d);

    printf("\nFAT:\nBlock  Next\n");
    for (int i = 0; i < BLOCKS; i++) {
        printf("%5d  ", i);
        if (fat[i] == FREE) printf("free\n");
        else if (fat[i] == EOC) printf("EOC\n");
        else printf("%d\n", fat[i]);
    }
    return 0;
}
