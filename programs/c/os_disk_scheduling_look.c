/* Course: CSC264 Operating Systems
 * Unit 6: Device Management - Disk scheduling: LOOK
 * Like SCAN, but the head only goes as far as the last request in each direction before reversing.
 * Request queue 98 183 37 122 14 124 65 67, head at 53, cylinders 0-199.
 * Build: gcc -Wall -Wextra -std=c11 os_disk_scheduling_look.c -o os_disk_scheduling_look
 * Run:   ./os_disk_scheduling_look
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
    for (int i = first_up; i < n; i++) {           /* up to the highest request */
        total += abs(req[i] - pos); pos = req[i]; printf(" -> %d", pos);
    }
    for (int i = first_up - 1; i >= 0; i--) {      /* then reverse immediately */
        total += abs(req[i] - pos); pos = req[i]; printf(" -> %d", pos);
    }
    printf("\nTotal head movement = %d cylinders\n", total);
    return 0;
}
