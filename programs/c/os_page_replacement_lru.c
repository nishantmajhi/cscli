/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Page replacement: Least Recently Used
 * Each frame records the time of its last use; on a fault the frame with
 * the oldest last-use time is replaced.
 * Build: gcc -Wall -Wextra -std=c11 os_page_replacement_lru.c -o os_page_replacement_lru
 * Run:   ./os_page_replacement_lru
 */
#include <stdio.h>

#define FRAMES 3

int main(void) {
    int ref[] = {7, 0, 1, 2, 0, 3, 0, 4, 2, 3, 0, 3, 2, 1, 2, 0, 1, 7, 0, 1};
    int n = sizeof ref / sizeof ref[0];
    int frames[FRAMES], last_used[FRAMES], faults = 0;
    for (int f = 0; f < FRAMES; f++) frames[f] = -1, last_used[f] = -1;

    printf("Ref | Frames    | Result\n");
    for (int t = 0; t < n; t++) {
        int slot = -1;
        for (int f = 0; f < FRAMES; f++)
            if (frames[f] == ref[t]) slot = f;
        int hit = slot >= 0;
        if (!hit) {
            faults++;
            slot = 0;                  /* empty frame or least recently used */
            for (int f = 0; f < FRAMES; f++) {
                if (frames[f] == -1) { slot = f; break; }
                if (last_used[f] < last_used[slot]) slot = f;
            }
            frames[slot] = ref[t];
        }
        last_used[slot] = t;           /* record this use */

        printf("%3d | ", ref[t]);
        for (int f = 0; f < FRAMES; f++)
            frames[f] < 0 ? printf(" - ") : printf("%2d ", frames[f]);
        printf("| %s\n", hit ? "hit" : "FAULT");
    }
    printf("Page faults = %d, hits = %d, hit ratio = %.2f\n", faults, n - faults,
           (double)(n - faults) / n);
    return 0;
}
