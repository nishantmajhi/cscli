/* Course: CSC264 Operating Systems
 * Unit 6: Device Management - Disk scheduling: SCAN (elevator)
 * The head moves toward the high end serving requests, goes to the last cylinder, then reverses.
 * Request queue 98 183 37 122 14 124 65 67, head at 53, cylinders 0-199.
 * Build: gcc -Wall -Wextra -std=c11 os_disk_scheduling_scan.c -o os_disk_scheduling_scan
 * Run:   ./os_disk_scheduling_scan
 */
#include <stdio.h>
#include <stdlib.h>

#define CYLINDERS 200

static int cmp(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }

int main(void) {
    int req[] = {98, 183, 37, 122, 14, 124, 65, 67};
    int n = sizeof req / sizeof req[0];
    int head = 53, total = 0, pos = head;
    qsort(req, (size_t)n, sizeof req[0], cmp);   /* sort cylinders ascending */

    int first_up = 0;                    /* first request >= head */
    while (first_up < n && req[first_up] < head) first_up++;

    printf("Order: %d", head);
    for (int i = first_up; i < n; i++) {           /* sweep up */
        total += abs(req[i] - pos); pos = req[i]; printf(" -> %d", pos);
    }
    if (first_up > 0) {                  /* go to the end before reversing */
        total += (CYLINDERS - 1) - pos; pos = CYLINDERS - 1; printf(" -> %d", pos);
        for (int i = first_up - 1; i >= 0; i--) {  /* sweep down */
            total += abs(req[i] - pos); pos = req[i]; printf(" -> %d", pos);
        }
    }
    printf("\nTotal head movement = %d cylinders\n", total);
    return 0;
}
