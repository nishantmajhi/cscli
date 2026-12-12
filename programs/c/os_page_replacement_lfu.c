/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Page replacement: Least Frequently Used
 * Each resident page has a reference counter; on a fault the page with the
 * smallest count is replaced (ties: the one loaded earliest). The counter
 * restarts when a page is brought in again.
 * Build: gcc -Wall -Wextra -std=c11 os_page_replacement_lfu.c -o os_page_replacement_lfu
 * Run:   ./os_page_replacement_lfu
 */
#include <stdio.h>

#define FRAMES 3

int main(void) {
    int ref[] = {7, 0, 1, 2, 0, 3, 0, 4, 2, 3, 0, 3, 2, 1, 2, 0, 1, 7, 0, 1};
    int n = sizeof ref / sizeof ref[0];
    int frames[FRAMES], count[FRAMES], loaded[FRAMES], faults = 0;
    for (int f = 0; f < FRAMES; f++) frames[f] = -1, count[f] = 0, loaded[f] = 0;

    printf("Ref | Frames (count)       | Result\n");
    for (int t = 0; t < n; t++) {
        int slot = -1;
        for (int f = 0; f < FRAMES; f++)
            if (frames[f] == ref[t]) slot = f;
        int hit = slot >= 0;
        if (hit) {
            count[slot]++;
        } else {
            faults++;
            slot = 0;
            for (int f = 0; f < FRAMES; f++) {
                if (frames[f] == -1) { slot = f; break; }
                if (count[f] < count[slot] ||
                    (count[f] == count[slot] && loaded[f] < loaded[slot]))
                    slot = f;
            }
            frames[slot] = ref[t];
            count[slot] = 1;
            loaded[slot] = t;
        }
        printf("%3d | ", ref[t]);
        for (int f = 0; f < FRAMES; f++)
            frames[f] < 0 ? printf("  -    ") : printf("%2d(%d)  ", frames[f], count[f]);
        printf("| %s\n", hit ? "hit" : "FAULT");
    }
    printf("Page faults = %d, hits = %d\n", faults, n - faults);
    return 0;
}
