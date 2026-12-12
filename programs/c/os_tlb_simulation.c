/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Translation Lookaside Buffer (TLB)
 * A 4-entry fully associative TLB (FIFO replacement) caches page->frame
 * mappings. Counts hits and misses for a reference string and computes the
 * effective memory access time (EAT).
 * Build: gcc -Wall -Wextra -std=c11 os_tlb_simulation.c -o os_tlb_simulation
 * Run:   ./os_tlb_simulation
 */
#include <stdio.h>

#define TLB_SIZE 4

int main(void) {
    int page_table[16];
    for (int i = 0; i < 16; i++) page_table[i] = (i * 7 + 3) % 16; /* sample mapping */

    int tlb_page[TLB_SIZE], tlb_frame[TLB_SIZE], used = 0, next = 0;
    int refs[] = {1, 2, 3, 1, 4, 5, 1, 2, 6, 1, 2, 3, 7, 1, 2};
    int n = sizeof refs / sizeof refs[0], hits = 0;

    printf("Page  TLB   Frame\n");
    for (int i = 0; i < n; i++) {
        int p = refs[i], frame = -1;
        for (int k = 0; k < used; k++)
            if (tlb_page[k] == p) { frame = tlb_frame[k]; break; }
        if (frame >= 0) {
            hits++;
            printf("%4d  hit   %5d\n", p, frame);
        } else {
            frame = page_table[p];                 /* walk the page table */
            if (used < TLB_SIZE) next = used++;
            tlb_page[next] = p;                    /* FIFO replacement */
            tlb_frame[next] = frame;
            next = (next + 1) % TLB_SIZE;
            printf("%4d  miss  %5d\n", p, frame);
        }
    }

    double ratio = (double)hits / n;
    double tlb_t = 20, mem_t = 100;                /* nanoseconds */
    double eat = ratio * (tlb_t + mem_t) + (1 - ratio) * (tlb_t + 2 * mem_t);
    printf("\nHits = %d, Misses = %d, Hit ratio = %.2f\n", hits, n - hits, ratio);
    printf("EAT = h(TLB+MEM) + (1-h)(TLB+2*MEM) = %.1f ns (TLB %.0f ns, memory %.0f ns)\n",
           eat, tlb_t, mem_t);
    return 0;
}
