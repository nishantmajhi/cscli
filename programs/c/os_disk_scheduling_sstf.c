/* Course: CSC264 Operating Systems
 * Unit 6: Device Management - Disk scheduling: SSTF (Shortest Seek Time First)
 * Always serve the pending request closest to the current head position.
 * Request queue 98 183 37 122 14 124 65 67, head at 53, cylinders 0-199.
 * Build: gcc -Wall -Wextra -std=c11 os_disk_scheduling_sstf.c -o os_disk_scheduling_sstf
 * Run:   ./os_disk_scheduling_sstf
 */
#include <stdio.h>
#include <stdlib.h>

#define CYLINDERS 200

int main(void) {
    int req[] = {98, 183, 37, 122, 14, 124, 65, 67};
    int n = sizeof req / sizeof req[0];
    int done[16] = {0};
    int head = 53, total = 0;

    printf("Order: %d", head);
    for (int k = 0; k < n; k++) {
        int best = -1;
        for (int i = 0; i < n; i++)
            if (!done[i] && (best == -1 || abs(req[i] - head) < abs(req[best] - head)))
                best = i;
        total += abs(req[best] - head);
        head = req[best];
        done[best] = 1;
        printf(" -> %d", head);
    }
    printf("\nTotal head movement = %d cylinders\n", total);
    printf("Average seek length = %.2f\n", (double)total / n);
    return 0;
}
