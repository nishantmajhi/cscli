/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Page replacement: FIFO and Belady's anomaly
 * Replaces the page that has been in memory longest. The run on the string
 * 1 2 3 4 1 2 5 1 2 3 4 5 with 3 and 4 frames shows Belady's anomaly
 * (more frames, more faults).
 * Build: gcc -Wall -Wextra -std=c11 os_page_replacement_fifo.c -o os_page_replacement_fifo
 * Run:   ./os_page_replacement_fifo
 */
#include <stdio.h>

#define MAXF 10

static int fifo(const int *ref, int n, int nframes, int verbose) {
    int frames[MAXF], next = 0, faults = 0;
    for (int i = 0; i < nframes; i++) frames[i] = -1;

    if (verbose) printf("Ref | Frames       | Result\n");
    for (int i = 0; i < n; i++) {
        int hit = 0;
        for (int f = 0; f < nframes; f++)
            if (frames[f] == ref[i]) hit = 1;
        if (!hit) {
            frames[next] = ref[i];             /* replace the oldest page */
            next = (next + 1) % nframes;
            faults++;
        }
        if (verbose) {
            printf("%3d | ", ref[i]);
            for (int f = 0; f < nframes; f++)
                frames[f] < 0 ? printf(" - ") : printf("%2d ", frames[f]);
            printf("%*s| %s\n", 3 * (4 - nframes) + 1, "", hit ? "hit" : "FAULT");
        }
    }
    return faults;
}

int main(void) {
    int ref[] = {7, 0, 1, 2, 0, 3, 0, 4, 2, 3, 0, 3, 2, 1, 2, 0, 1, 7, 0, 1};
    int n = sizeof ref / sizeof ref[0];
    printf("FIFO with 3 frames:\n");
    int f = fifo(ref, n, 3, 1);
    printf("Page faults = %d, hits = %d\n\n", f, n - f);

    int belady[] = {1, 2, 3, 4, 1, 2, 5, 1, 2, 3, 4, 5};
    int m = sizeof belady / sizeof belady[0];
    printf("Belady's anomaly on 1 2 3 4 1 2 5 1 2 3 4 5:\n");
    for (int k = 3; k <= 4; k++)
        printf("  %d frames -> %d page faults\n", k, fifo(belady, m, k, 0));
    return 0;
}
