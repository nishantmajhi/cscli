/* Course: CSC264 Operating Systems
 * Unit 6: Device Management - Disk scheduling: C-SCAN (circular SCAN)
 * The head sweeps up to the last cylinder, jumps back to cylinder 0 and sweeps up again (uniform wait).
 * Request queue 98 183 37 122 14 124 65 67, head at 53, cylinders 0-199.
 * Build: gcc -Wall -Wextra -std=c11 os_disk_scheduling_cscan.c -o os_disk_scheduling_cscan
 * Run:   ./os_disk_scheduling_cscan
 */
#include <stdio.h>
#include <stdlib.h>

#define CYLINDERS 200

static int cmp(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }

int main(void) {
    int req[] = {98, 183, 37, 122, 14, 124, 65, 67};
    int n = sizeof req / sizeof req[0];
    int head = 53, total = 0, pos = head;
    qsort(req, (size_t)n, sizeof req[0], cmp);

    int first_up = 0;
    while (first_up < n && req[first_up] < head) first_up++;

    printf("Order: %d", head);
    for (int i = first_up; i < n; i++) {
        total += abs(req[i] - pos); pos = req[i]; printf(" -> %d", pos);
    }
    if (first_up > 0) {
        total += (CYLINDERS - 1) - pos;  /* to the end ... */
        printf(" -> %d", CYLINDERS - 1);
        total += CYLINDERS - 1;          /* ... and the return jump to 0 (counted here) */
        pos = 0;
        printf(" -> 0");
        for (int i = 0; i < first_up; i++) {
            total += req[i] - pos; pos = req[i]; printf(" -> %d", pos);
        }
    }
    printf("\nTotal head movement = %d cylinders (including the %d-cylinder return)\n",
           total, CYLINDERS - 1);
    return 0;
}
