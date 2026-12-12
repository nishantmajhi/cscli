/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Page replacement: Optimal (OPT / MIN)
 * Replace the page that will not be used for the longest time in the
 * future. Not implementable in a real OS (needs the future), but gives the
 * minimum possible number of faults, used as a benchmark.
 * Build: gcc -Wall -Wextra -std=c11 os_page_replacement_optimal.c -o os_page_replacement_optimal
 * Run:   ./os_page_replacement_optimal
 */
#include <stdio.h>

#define FRAMES 3

int main(void) {
    int ref[] = {7, 0, 1, 2, 0, 3, 0, 4, 2, 3, 0, 3, 2, 1, 2, 0, 1, 7, 0, 1};
    int n = sizeof ref / sizeof ref[0];
    int frames[FRAMES], faults = 0;
    for (int f = 0; f < FRAMES; f++) frames[f] = -1;

    printf("Ref | Frames    | Result\n");
    for (int t = 0; t < n; t++) {
        int hit = 0;
        for (int f = 0; f < FRAMES; f++)
            if (frames[f] == ref[t]) hit = 1;
        if (!hit) {
            faults++;
            int victim = -1, farthest = -1;
            for (int f = 0; f < FRAMES; f++) {
                if (frames[f] == -1) { victim = f; break; }
                int next = n;          /* n means "never used again" */
                for (int k = t + 1; k < n; k++)
                    if (ref[k] == frames[f]) { next = k; break; }
                if (next > farthest) { farthest = next; victim = f; }
            }
            frames[victim] = ref[t];
        }
        printf("%3d | ", ref[t]);
        for (int f = 0; f < FRAMES; f++)
            frames[f] < 0 ? printf(" - ") : printf("%2d ", frames[f]);
        printf("| %s\n", hit ? "hit" : "FAULT");
    }
    printf("Page faults = %d, hits = %d\n", faults, n - faults);
    return 0;
}
