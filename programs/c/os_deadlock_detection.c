/* Course: CSC264 Operating Systems
 * Unit 3: Process Deadlocks - Deadlock detection (multiple resource instances)
 * Uses the current Allocation and Request matrices and the Available vector:
 * repeatedly mark processes whose requests can be satisfied; unmarked
 * processes at the end are deadlocked.
 * Build: gcc -Wall -Wextra -std=c11 os_deadlock_detection.c -o os_deadlock_detection
 * Run:   ./os_deadlock_detection
 */
#include <stdio.h>
#include <string.h>

#define P 5
#define R 3

static int detect(int alloc[P][R], int req[P][R], const int avail[R]) {
    int work[R], finish[P], deadlocked = 0;
    memcpy(work, avail, sizeof work);
    for (int i = 0; i < P; i++) {
        /* a process holding nothing cannot be part of a deadlock */
        finish[i] = 1;
        for (int j = 0; j < R; j++)
            if (alloc[i][j] != 0) finish[i] = 0;
    }

    int progress = 1;
    while (progress) {
        progress = 0;
        for (int i = 0; i < P; i++) {
            if (finish[i]) continue;
            int ok = 1;
            for (int j = 0; j < R; j++)
                if (req[i][j] > work[j]) { ok = 0; break; }
            if (ok) {
                /* optimistic: assume Pi finishes and returns its resources */
                for (int j = 0; j < R; j++) work[j] += alloc[i][j];
                finish[i] = 1;
                progress = 1;
                printf("  P%d can complete, work = (%d %d %d)\n", i, work[0], work[1], work[2]);
            }
        }
    }
    for (int i = 0; i < P; i++)
        if (!finish[i]) {
            if (!deadlocked) printf("  Deadlocked processes:");
            printf(" P%d", i);
            deadlocked++;
        }
    if (deadlocked) printf("\n");
    else printf("  No deadlock.\n");
    return deadlocked;
}

int main(void) {
    int alloc[P][R] = {{0, 1, 0}, {2, 0, 0}, {3, 0, 3}, {2, 1, 1}, {0, 0, 2}};
    int req[P][R]   = {{0, 0, 0}, {2, 0, 2}, {0, 0, 0}, {1, 0, 0}, {0, 0, 2}};
    int avail[R]    = {0, 0, 0};

    printf("Case 1 (Silberschatz example):\n");
    detect(alloc, req, avail);

    req[2][2] = 1; /* P2 now requests one more instance of C */
    printf("\nCase 2 (P2 additionally requests 1 instance of C):\n");
    detect(alloc, req, avail);
    return 0;
}
