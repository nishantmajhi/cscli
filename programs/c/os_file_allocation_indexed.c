/* Course: CSC264 Operating Systems
 * Unit 5: File Management - Indexed allocation and i-nodes
 * An i-node holds file attributes, 10 direct block pointers and one single
 * indirect pointer (a block full of pointers). Computes which disk block
 * holds a byte offset, and the maximum file size.
 * Build: gcc -Wall -Wextra -std=c11 os_file_allocation_indexed.c -o os_file_allocation_indexed
 * Run:   ./os_file_allocation_indexed
 */
#include <stdio.h>

#define BLOCK_SIZE 1024
#define NDIRECT 10
#define PTRS_PER_BLOCK (BLOCK_SIZE / 4)    /* 4-byte block numbers */

struct inode {
    int size;                 /* bytes */
    int owner, mode;
    int direct[NDIRECT];
    int single_indirect;      /* block number of the index block */
};

static int index_block[PTRS_PER_BLOCK];    /* contents of the indirect block */

static int block_for_offset(const struct inode *ip, long offset) {
    long lbn = offset / BLOCK_SIZE;        /* logical block number */
    if (lbn < NDIRECT) return ip->direct[lbn];
    lbn -= NDIRECT;
    if (lbn < PTRS_PER_BLOCK) return index_block[lbn]; /* one extra disk read */
    return -1;
}

int main(void) {
    struct inode ino = {14000, 1000, 0644, {0}, 900};
    for (int i = 0; i < NDIRECT; i++) ino.direct[i] = 100 + i * 3;   /* scattered */
    for (int i = 0; i < PTRS_PER_BLOCK; i++) index_block[i] = 500 + i;

    printf("i-node: size=%d bytes, owner=%d, mode=%o\n", ino.size, ino.owner, ino.mode);
    printf("Direct pointers: ");
    for (int i = 0; i < NDIRECT; i++) printf("%d ", ino.direct[i]);
    printf("\nSingle indirect block: %d\n\n", ino.single_indirect);

    long offsets[] = {0, 5000, 10239, 10240, 13999};
    printf("Byte offset  Logical block  Disk block\n");
    for (int i = 0; i < 5; i++)
        printf("%11ld  %13ld  %10d%s\n", offsets[i], offsets[i] / BLOCK_SIZE,
               block_for_offset(&ino, offsets[i]),
               offsets[i] / BLOCK_SIZE >= NDIRECT ? "  (via indirect block)" : "");

    long max = (long)(NDIRECT + PTRS_PER_BLOCK) * BLOCK_SIZE;
    printf("\nMax file size with %d direct + 1 indirect = (%d + %d) * %d = %ld bytes\n",
           NDIRECT, NDIRECT, PTRS_PER_BLOCK, BLOCK_SIZE, max);
    return 0;
}
