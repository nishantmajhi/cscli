/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Memory management with bitmaps
 * Memory is divided into allocation units; one bit per unit records whether
 * it is used. Allocating k units means searching the bitmap for a run of k
 * zero bits.
 * Build: gcc -Wall -Wextra -std=c11 os_memory_bitmap.c -o os_memory_bitmap
 * Run:   ./os_memory_bitmap
 */
#include <stdio.h>

#define UNITS 32
static unsigned char bitmap[UNITS / 8];   /* 32 units -> 4 bytes */

static int get_bit(int i) { return (bitmap[i / 8] >> (i % 8)) & 1; }
static void set_bit(int i, int v) {
    if (v) bitmap[i / 8] |= (unsigned char)(1u << (i % 8));
    else bitmap[i / 8] &= (unsigned char)~(1u << (i % 8));
}

static void show(void) {
    printf("Bitmap: ");
    for (int i = 0; i < UNITS; i++) {
        printf("%d", get_bit(i));
        if (i % 8 == 7) printf(" ");
    }
    printf("\n");
}

/* first fit search for k consecutive free units; returns start or -1 */
static int alloc_units(int k) {
    int run = 0;
    for (int i = 0; i < UNITS; i++) {
        run = get_bit(i) ? 0 : run + 1;
        if (run == k) {
            int start = i - k + 1;
            for (int j = start; j <= i; j++) set_bit(j, 1);
            return start;
        }
    }
    return -1;
}

static void free_units(int start, int k) {
    for (int j = start; j < start + k; j++) set_bit(j, 0);
}

int main(void) {
    show();
    int a = alloc_units(5);  printf("A: 5 units at %d\n", a);
    int b = alloc_units(3);  printf("B: 3 units at %d\n", b);
    int c = alloc_units(6);  printf("C: 6 units at %d\n", c);
    show();
    free_units(b, 3);        printf("Free B\n");
    show();
    int d = alloc_units(2);  printf("D: 2 units at %d (reuses B's hole)\n", d);
    int e = alloc_units(20); printf("E: 20 units at %d (-1 = no run long enough)\n", e);
    show();
    return 0;
}
