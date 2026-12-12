/* Course: CSC264 Operating Systems
 * Unit 3: Process Deadlocks - Deadlock avoidance: Banker's algorithm
 * Computes the Need matrix, runs the safety algorithm to find a safe
 * sequence, then evaluates resource requests (resource-request algorithm).
 * Build: gcc -Wall -Wextra -std=c11 os_bankers_algorithm.c -o os_bankers_algorithm
 * Run:   ./os_bankers_algorithm   (classic Silberschatz data: 5 processes, 3 resources)
 */
#include <stdio.h>
#include <string.h>

#define P 5
#define R 3

static int allocation[P][R] = {{0, 1, 0}, {2, 0, 0}, {3, 0, 2}, {2, 1, 1}, {0, 0, 2}};
static int max[P][R]        = {{7, 5, 3}, {3, 2, 2}, {9, 0, 2}, {2, 2, 2}, {4, 3, 3}};
static int available[R]     = {3, 3, 2};
static int need[P][R];

static void compute_need(void) {
    for (int i = 0; i < P; i++)
        for (int j = 0; j < R; j++)
            need[i][j] = max[i][j] - allocation[i][j]; /* Need = Max - Allocation */
}

/* Safety algorithm: returns 1 if safe and fills seq[] with a safe sequence */
static int is_safe(int seq[P]) {
    int work[R], finish[P] = {0}, count = 0;
    memcpy(work, available, sizeof work);

    while (count < P) {
        int found = 0;
        for (int i = 0; i < P; i++) {
            if (finish[i])
                continue;
            int ok = 1;
            for (int j = 0; j < R; j++)
                if (need[i][j] > work[j]) { ok = 0; break; }
            if (ok) {               /* Pi can finish and release its resources */
                for (int j = 0; j < R; j++)
                    work[j] += allocation[i][j];
                finish[i] = 1;
                seq[count++] = i;
                found = 1;
            }
        }
        if (!found)
            return 0;               /* no process can proceed: unsafe */
    }
    return 1;
}

static void print_state(void) {
    printf("Process  Allocation  Max      Need\n");
    for (int i = 0; i < P; i++) {
        printf("P%d       ", i);
        for (int j = 0; j < R; j++) printf("%d ", allocation[i][j]);
        printf("      ");
        for (int j = 0; j < R; j++) printf("%d ", max[i][j]);
        printf("   ");
        for (int j = 0; j < R; j++) printf("%d ", need[i][j]);
        printf("\n");
    }
    printf("Available: ");
    for (int j = 0; j < R; j++) printf("%d ", available[j]);
    printf("\n");
}

/* Resource-request algorithm for process pid */
static void request(int pid, const int req[R]) {
    int seq[P];
    printf("\nRequest from P%d: (%d %d %d)\n", pid, req[0], req[1], req[2]);
    for (int j = 0; j < R; j++) {
        if (req[j] > need[pid][j]) {
            printf("  Error: request exceeds maximum claim. Denied.\n");
            return;
        }
        if (req[j] > available[j]) {
            printf("  Resources not available: P%d must wait.\n", pid);
            return;
        }
    }
    /* pretend to allocate, then test safety */
    for (int j = 0; j < R; j++) {
        available[j] -= req[j];
        allocation[pid][j] += req[j];
        need[pid][j] -= req[j];
    }
    if (is_safe(seq)) {
        printf("  New state is SAFE -> request granted. Safe sequence: ");
        for (int i = 0; i < P; i++) printf("P%d%s", seq[i], i < P - 1 ? " -> " : "\n");
    } else {
        printf("  New state would be UNSAFE -> request denied, state rolled back.\n");
        for (int j = 0; j < R; j++) {
            available[j] += req[j];
            allocation[pid][j] -= req[j];
            need[pid][j] += req[j];
        }
    }
}

int main(void) {
    int seq[P];
    compute_need();
    print_state();

    if (is_safe(seq)) {
        printf("\nSystem is in a SAFE state. Safe sequence: ");
        for (int i = 0; i < P; i++) printf("P%d%s", seq[i], i < P - 1 ? " -> " : "\n");
    } else {
        printf("\nSystem is NOT in a safe state.\n");
    }

    int r1[R] = {1, 0, 2};
    request(1, r1);          /* granted */
    int r2[R] = {3, 3, 0};
    request(4, r2);          /* not enough available */
    int r3[R] = {0, 2, 0};
    request(0, r3);          /* would be unsafe */
    return 0;
}
