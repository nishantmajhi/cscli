/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Paging: logical to physical address translation
 * Page size 1 KB, a 16-bit logical address = page number (6 bits) + offset
 * (10 bits). The page table maps pages to frames; an invalid entry causes a
 * page fault.
 * Build: gcc -Wall -Wextra -std=c11 os_paging_address_translation.c -o os_paging_address_translation
 * Run:   ./os_paging_address_translation
 */
#include <stdio.h>

#define PAGE_SIZE 1024
#define OFFSET_BITS 10
#define NUM_PAGES 8

struct pte { int valid; int frame; };

int main(void) {
    struct pte page_table[NUM_PAGES] = {
        {1, 5}, {1, 2}, {0, 0}, {1, 7}, {1, 0}, {0, 0}, {1, 3}, {0, 0}};
    unsigned logical[] = {0, 1023, 1024, 2500, 3100, 4200, 6500, 9000};
    int n = sizeof logical / sizeof logical[0];

    printf("Page size = %d bytes\n\nPage table:\nPage  Valid  Frame\n", PAGE_SIZE);
    for (int i = 0; i < NUM_PAGES; i++)
        printf("%4d  %5d  %5d\n", i, page_table[i].valid, page_table[i].frame);

    printf("\nLogical  Page  Offset  Physical\n");
    for (int i = 0; i < n; i++) {
        unsigned page = logical[i] >> OFFSET_BITS;        /* = logical / PAGE_SIZE */
        unsigned offset = logical[i] & (PAGE_SIZE - 1);    /* = logical % PAGE_SIZE */
        printf("%7u  %4u  %6u  ", logical[i], page, offset);
        if (page >= NUM_PAGES)
            printf("ERROR: page beyond page table (protection trap)\n");
        else if (!page_table[page].valid)
            printf("PAGE FAULT (page not in memory)\n");
        else
            printf("%u (frame %d)\n",
                   ((unsigned)page_table[page].frame << OFFSET_BITS) | offset,
                   page_table[page].frame);
    }
    return 0;
}
