/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Page replacement: Second Chance
 * FIFO queue with a reference bit R. The oldest page is inspected: if R=1
 * it is cleared and the page moved to the back of the queue (second
 * chance); if R=0 it is replaced.
 * Build: gcc -Wall -Wextra -std=c11 os_page_replacement_second_chance.c -o os_page_replacement_second_chance
 * Run:   ./os_page_replacement_second_chance
 */
#include <stdio.h>

#define FRAMES 3

static int page[FRAMES], rbit[FRAMES], size = 0; /* page[0] is the oldest */

static void show(void) {
    printf("queue(oldest first): ");
    for (int i = 0; i < size; i++) printf("%d(R=%d) ", page[i], rbit[i]);
}

int main(void) {
    int ref[] = {2, 3, 2, 1, 5, 2, 4, 5, 3, 2, 5, 2};
    int n = sizeof ref / sizeof ref[0], faults = 0;

    for (int t = 0; t < n; t++) {
        int hit = 0;
        for (int i = 0; i < size; i++)
            if (page[i] == ref[t]) { rbit[i] = 1; hit = 1; }  /* referenced */
        if (!hit) {
            faults++;
            if (size == FRAMES) {
                while (rbit[0] == 1) {        /* give second chance */
                    int p = page[0];
                    for (int i = 0; i < size - 1; i++) page[i] = page[i + 1], rbit[i] = rbit[i + 1];
                    page[size - 1] = p;
                    rbit[size - 1] = 0;       /* treated like a newly loaded page */
                }
                for (int i = 0; i < size - 1; i++) page[i] = page[i + 1], rbit[i] = rbit[i + 1];
                size--;                       /* oldest page with R=0 evicted */
            }
            page[size] = ref[t];
            rbit[size++] = 0;
        }
        printf("Ref %d: %-5s ", ref[t], hit ? "hit" : "FAULT");
        show();
        printf("\n");
    }
    printf("Page faults = %d, hits = %d\n", faults, n - faults);
    return 0;
}
