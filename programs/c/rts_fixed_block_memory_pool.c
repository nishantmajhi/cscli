/* Course: CSC485 Real Time Systems
 * Unit 5: Real-Time Memory Management - block (partition) memory pools
 * malloc() has unpredictable execution time and fragments memory. RTOSes
 * use pools of fixed-size blocks: a static array is pre-divided into
 * blocks linked in a free list, so allocate and free are O(1) and never
 * fragment. Several pools of different block sizes cover different needs.
 * Build: gcc -Wall -Wextra -std=c11 rts_fixed_block_memory_pool.c -o rts_fixed_block_memory_pool
 * Run:   ./rts_fixed_block_memory_pool
 */
#include <stddef.h>
#include <stdio.h>
#include <string.h>

struct pool {
    const char *name;
    size_t block_size, nblocks, used, high_water;
    unsigned char *memory;     /* statically allocated area */
    void *free_list;           /* first free block; each free block stores the next pointer */
};

static void pool_init(struct pool *p, const char *name, void *mem, size_t block_size, size_t n) {
    p->name = name;
    p->block_size = block_size < sizeof(void *) ? sizeof(void *) : block_size;
    p->nblocks = n;
    p->used = p->high_water = 0;
    p->memory = mem;
    p->free_list = NULL;
    for (size_t i = n; i-- > 0;) {             /* thread all blocks onto the free list */
        void **blk = (void **)(p->memory + i * p->block_size);
        *blk = p->free_list;
        p->free_list = blk;
    }
}

static void *pool_alloc(struct pool *p) {      /* O(1): pop the head */
    void **blk = p->free_list;
    if (!blk) return NULL;                     /* exhausted: caller must handle it */
    p->free_list = *blk;
    if (++p->used > p->high_water) p->high_water = p->used;
    return blk;
}

static void pool_free(struct pool *p, void *ptr) {   /* O(1): push on the head */
    void **blk = ptr;
    *blk = p->free_list;
    p->free_list = blk;
    p->used--;
}

/* storage reserved at compile time (aligned for any object) */
static _Alignas(max_align_t) unsigned char small_area[16 * 32];
static _Alignas(max_align_t) unsigned char large_area[4 * 256];

struct message { int id; char text[24]; };

int main(void) {
    struct pool small, large;
    pool_init(&small, "small (32 B)", small_area, 32, 16);
    pool_init(&large, "large (256 B)", large_area, 256, 4);

    struct message *msgs[20];
    int got = 0;
    for (int i = 0; i < 20; i++) {
        msgs[i] = pool_alloc(&small);
        if (!msgs[i]) { printf("allocation %d failed: pool exhausted (no blocking, no fragmentation)\n", i); break; }
        msgs[i]->id = i;
        snprintf(msgs[i]->text, sizeof msgs[i]->text, "sensor sample %d", i);
        got++;
    }
    printf("allocated %d messages; first: \"%s\", last: \"%s\"\n", got, msgs[0]->text, msgs[got - 1]->text);

    for (int i = 0; i < got; i += 2) pool_free(&small, msgs[i]);  /* free every other block */
    printf("freed %d blocks; used now %zu\n", (got + 1) / 2, small.used);
    void *again = pool_alloc(&small);
    printf("re-allocated a block at offset %td (a freed block is reused immediately)\n",
           (unsigned char *)again - small_area);

    void *buf = pool_alloc(&large);
    memset(buf, 0, large.block_size);

    struct pool *pools[] = {&small, &large};
    printf("\nPool            block  total  used  high-water\n");
    for (int i = 0; i < 2; i++)
        printf("%-14s %6zu %6zu %5zu %11zu\n", pools[i]->name, pools[i]->block_size,
               pools[i]->nblocks, pools[i]->used, pools[i]->high_water);
    return 0;
}
