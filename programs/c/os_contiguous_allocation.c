/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Allocation strategies: First, Best, Worst fit
 * Allocates processes into fixed holes (variable partitions) with each
 * strategy and shows which hole each process gets and the leftover space.
 * Build: gcc -Wall -Wextra -std=c11 os_contiguous_allocation.c -o os_contiguous_allocation
 * Run:   ./os_contiguous_allocation
 */
#include <stdio.h>
#include <string.h>

#define NB 5
#define NP 4

enum strategy { FIRST_FIT, BEST_FIT, WORST_FIT };

static void allocate(enum strategy s, const int blocks_in[NB], const int procs[NP]) {
    static const char *names[] = {"First Fit", "Best Fit", "Worst Fit"};
    int blocks[NB], where[NP];
    memcpy(blocks, blocks_in, sizeof blocks);

    for (int i = 0; i < NP; i++) {
        where[i] = -1;
        for (int b = 0; b < NB; b++) {
            if (blocks[b] < procs[i]) continue;
            if (s == FIRST_FIT) { where[i] = b; break; }       /* first hole big enough */
            if (where[i] == -1 ||
                (s == BEST_FIT && blocks[b] < blocks[where[i]]) ||   /* smallest that fits */
                (s == WORST_FIT && blocks[b] > blocks[where[i]]))    /* largest hole */
                where[i] = b;
        }
        if (where[i] != -1) blocks[where[i]] -= procs[i];
    }

    printf("\n%s\nProcess  Size  Block  Hole left\n", names[s]);
    for (int i = 0; i < NP; i++) {
        if (where[i] == -1)
            printf("P%-6d %5d  ---    not allocated (must wait)\n", i + 1, procs[i]);
        else
            printf("P%-6d %5d  B%-4d  %d\n", i + 1, procs[i], where[i] + 1, blocks[where[i]]);
    }
    int free_total = 0;
    for (int b = 0; b < NB; b++) free_total += blocks[b];
    printf("Total free memory left = %d KB (external fragmentation if unusable)\n", free_total);
}

int main(void) {
    int blocks[NB] = {100, 500, 200, 300, 600}; /* hole sizes in KB */
    int procs[NP] = {212, 417, 112, 426};      /* process sizes in KB */

    printf("Holes:     ");
    for (int b = 0; b < NB; b++) printf("B%d=%dK ", b + 1, blocks[b]);
    printf("\nProcesses: ");
    for (int i = 0; i < NP; i++) printf("P%d=%dK ", i + 1, procs[i]);
    printf("\n");

    allocate(FIRST_FIT, blocks, procs);
    allocate(BEST_FIT, blocks, procs);
    allocate(WORST_FIT, blocks, procs);
    return 0;
}
