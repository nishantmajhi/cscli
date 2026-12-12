/* Course: CSC264 Operating Systems
 * Unit 5: File Management - Implementing files: linked list allocation
 * Each block stores a pointer to the next block of the file; the directory
 * stores only the first block. Blocks can be anywhere, so there is no
 * external fragmentation, but random access needs to follow the chain.
 * Build: gcc -Wall -Wextra -std=c11 os_file_allocation_linked.c -o os_file_allocation_linked
 * Run:   ./os_file_allocation_linked
 */
#include <stdio.h>

#define BLOCKS 20
#define END -1

static int used[BLOCKS];
static int next_block[BLOCKS];       /* pointer stored inside each disk block */

int main(void) {
    /* blocks already used by other files */
    int busy[] = {0, 1, 4, 5, 8, 12, 13};
    for (unsigned i = 0; i < sizeof busy / sizeof busy[0]; i++) used[busy[i]] = 1;

    /* allocate a 6-block file in whatever free blocks exist */
    int length = 6, first = END, prev = END;
    for (int b = 0; b < BLOCKS && length > 0; b++) {
        if (used[b]) continue;
        used[b] = 1;
        next_block[b] = END;
        if (prev == END) first = b;
        else next_block[prev] = b;
        prev = b;
        length--;
    }

    printf("Directory entry: file \"notes.txt\" start = %d\n", first);
    printf("Chain: ");
    for (int b = first; b != END; b = next_block[b])
        printf("%d%s", b, next_block[b] == END ? " -> END\n" : " -> ");

    /* random access: reach logical block 4 by following pointers */
    int b = first, hops = 0;
    for (int k = 0; k < 4; k++) { b = next_block[b]; hops++; }
    printf("Logical block 4 is disk block %d (needed %d disk reads to find it)\n", b, hops);
    return 0;
}
