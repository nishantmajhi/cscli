/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Page replacement: Clock
 * Same policy as second chance, but frames form a circular list with a
 * "hand" pointer, so no pages need to be moved in a queue.
 * Build: gcc -Wall -Wextra -std=c11 os_page_replacement_clock.c -o os_page_replacement_clock
 * Run:   ./os_page_replacement_clock
 */
#include <stdio.h>

#define FRAMES 4

int main(void) {
    int ref[] = {1, 2, 3, 4, 1, 2, 5, 1, 2, 3, 4, 5, 6, 1};
    int n = sizeof ref / sizeof ref[0];
    int page[FRAMES], rbit[FRAMES], hand = 0, faults = 0;
    for (int f = 0; f < FRAMES; f++) page[f] = -1, rbit[f] = 0;

    for (int t = 0; t < n; t++) {
        int hit = 0;
        for (int f = 0; f < FRAMES; f++)
            if (page[f] == ref[t]) { rbit[f] = 1; hit = 1; }
        if (!hit) {
            faults++;
            while (page[hand] != -1 && rbit[hand] == 1) {
                rbit[hand] = 0;               /* clear and advance the hand */
                hand = (hand + 1) % FRAMES;
            }
            page[hand] = ref[t];              /* replace page under the hand */
            rbit[hand] = 1;
            hand = (hand + 1) % FRAMES;
        }
        printf("Ref %d: %-5s frames:", ref[t], hit ? "hit" : "FAULT");
        for (int f = 0; f < FRAMES; f++) {
            if (page[f] < 0) printf("  -   ");
            else printf(" %d(R%d)", page[f], rbit[f]);
        }
        printf("  hand->%d\n", hand);
    }
    printf("Page faults = %d, hits = %d\n", faults, n - faults);
    return 0;
}
