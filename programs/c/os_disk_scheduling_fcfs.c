/* Course: CSC264 Operating Systems
 * Unit 6: Device Management - Disk scheduling: FCFS (First-Come First-Served)
 * Requests are served strictly in arrival order.
 * Request queue 98 183 37 122 14 124 65 67, head at 53, cylinders 0-199.
 * Build: gcc -Wall -Wextra -std=c11 os_disk_scheduling_fcfs.c -o os_disk_scheduling_fcfs
 * Run:   ./os_disk_scheduling_fcfs
 */
#include <stdio.h>
#include <stdlib.h>

#define CYLINDERS 200

int main(void) {
    int req[] = {98, 183, 37, 122, 14, 124, 65, 67};
    int n = sizeof req / sizeof req[0];
    int head = 53, total = 0;

    printf("Order: %d", head);
    for (int i = 0; i < n; i++) {
        total += abs(req[i] - head);   /* seek distance */
        head = req[i];
        printf(" -> %d", head);
    }
    printf("\nTotal head movement = %d cylinders\n", total);
    printf("Average seek length = %.2f\n", (double)total / n);
    return 0;
}
