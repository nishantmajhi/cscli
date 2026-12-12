/* Course: CSC264 Operating Systems
 * Unit 5: File Management - Free space management: bitmap (bit vector)
 * One bit per disk block (1 = free, 0 = allocated, as in Silberschatz).
 * Finds the first free block with word-at-a-time scanning and shows the
 * formula block = word * bits_per_word + bit offset.
 * Build: gcc -Wall -Wextra -std=c11 os_free_space_bitmap.c -o os_free_space_bitmap
 * Run:   ./os_free_space_bitmap
 */
#include <stdint.h>
#include <stdio.h>

#define BLOCKS 64
static uint8_t bitmap[BLOCKS / 8];        /* bit = 1 means free */

static void set_free(int b, int is_free) {
    if (is_free) bitmap[b / 8] |= (uint8_t)(1u << (b % 8));
    else bitmap[b / 8] &= (uint8_t)~(1u << (b % 8));
}

static int first_free(void) {
    for (int w = 0; w < BLOCKS / 8; w++) {
        if (bitmap[w] == 0) continue;      /* skip words with no free block */
        for (int bit = 0; bit < 8; bit++)
            if (bitmap[w] & (1u << bit)) return w * 8 + bit;
    }
    return -1;
}

static void show(void) {
    printf("Bitmap: ");
    for (int b = 0; b < BLOCKS; b++) {
        printf("%d", (bitmap[b / 8] >> (b % 8)) & 1);
        if (b % 8 == 7) printf(" ");
    }
    printf("\n");
}

int main(void) {
    for (int b = 0; b < BLOCKS; b++) set_free(b, 1);
    for (int b = 0; b < 19; b++) set_free(b, 0);   /* blocks 0..18 in use */
    int extra[] = {20, 21, 25};
    for (int i = 0; i < 3; i++) set_free(extra[i], 0);
    show();

    printf("First free block = %d\n", first_free());
    for (int k = 0; k < 3; k++) {
        int b = first_free();
        set_free(b, 0);
        printf("Allocated block %d\n", b);
    }
    set_free(5, 1);
    printf("Freed block 5\n");
    show();
    printf("First free block now = %d\n", first_free());

    int nfree = 0;
    for (int b = 0; b < BLOCKS; b++) nfree += (bitmap[b / 8] >> (b % 8)) & 1;
    printf("Free blocks = %d of %d; bitmap size = %d bytes\n", nfree, BLOCKS, BLOCKS / 8);
    return 0;
}
