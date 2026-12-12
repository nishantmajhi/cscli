/* Course: CSC485 Real Time Systems
 * Unit 3 / 5: Real-time scheduling policies and memory locking on Linux
 * Shows the priority ranges of SCHED_FIFO and SCHED_RR, then tries to make
 * the process a fixed-priority real-time task with sched_setscheduler() and
 * to lock its memory with mlockall() (both need root or CAP_SYS_NICE /
 * CAP_IPC_LOCK; the program explains a failure instead of aborting).
 * Build: gcc -Wall -Wextra -std=c11 rts_sched_fifo_policy.c -o rts_sched_fifo_policy
 * Run:   ./rts_sched_fifo_policy   (sudo for the privileged parts)
 */
#define _GNU_SOURCE
#include <errno.h>
#include <sched.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>

static const char *policy_name(int p) {
    switch (p) {
    case SCHED_OTHER: return "SCHED_OTHER (time-sharing, CFS)";
    case SCHED_FIFO: return "SCHED_FIFO (fixed priority, run until block/yield)";
    case SCHED_RR: return "SCHED_RR (fixed priority, round robin among equals)";
    default: return "other";
    }
}

int main(void) {
    printf("SCHED_FIFO priorities: %d..%d\n", sched_get_priority_min(SCHED_FIFO), sched_get_priority_max(SCHED_FIFO));
    printf("SCHED_RR   priorities: %d..%d\n", sched_get_priority_min(SCHED_RR), sched_get_priority_max(SCHED_RR));
    struct timespec q;
    if (sched_rr_get_interval(0, &q) == 0)
        printf("SCHED_RR time slice: %.1f ms\n", q.tv_sec * 1e3 + q.tv_nsec / 1e6);
    printf("Current policy: %s\n", policy_name(sched_getscheduler(0)));

    struct sched_param sp = {.sched_priority = 50};
    if (sched_setscheduler(0, SCHED_FIFO, &sp) == 0) {
        printf("Now running as %s, priority %d\n", policy_name(sched_getscheduler(0)), sp.sched_priority);
        printf("  (a SCHED_FIFO task that never blocks would starve all normal tasks!)\n");
    } else {
        printf("sched_setscheduler(SCHED_FIFO) failed: %s (needs root/CAP_SYS_NICE)\n", strerror(errno));
    }

    /* lock all current and future pages in RAM: no page faults during deadlines */
    if (mlockall(MCL_CURRENT | MCL_FUTURE) == 0) {
        printf("mlockall succeeded: memory will not be paged out\n");
        munlockall();
    } else {
        printf("mlockall failed: %s (needs root/CAP_IPC_LOCK or a higher RLIMIT_MEMLOCK)\n", strerror(errno));
    }

    /* return to normal scheduling */
    sp.sched_priority = 0;
    sched_setscheduler(0, SCHED_OTHER, &sp);
    printf("Back to %s\n", policy_name(sched_getscheduler(0)));
    return 0;
}
