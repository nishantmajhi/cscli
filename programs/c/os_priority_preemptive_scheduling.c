/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Preemptive priority scheduling with aging
 * Each tick the arrived process with the best (lowest) priority number runs;
 * a newly arrived higher-priority process preempts. Optional aging lowers
 * the priority number of processes that have waited AGING_INTERVAL ticks,
 * preventing starvation.
 * Build: gcc -Wall -Wextra -std=c11 os_priority_preemptive_scheduling.c -o os_priority_preemptive_scheduling
 * Run:   ./os_priority_preemptive_scheduling
 */
#include <stdio.h>

#define MAXT 200
#define AGING_INTERVAL 5   /* set to 0 to disable aging */

struct process {
    char name[4];
    int arrival, burst, priority;
    int remaining, effective, waited, completion;
};

int main(void) {
    struct process p[] = {
        {"P1", 0, 5, 4, 0, 0, 0, 0},
        {"P2", 1, 4, 2, 0, 0, 0, 0},
        {"P3", 2, 2, 1, 0, 0, 0, 0},
        {"P4", 4, 6, 3, 0, 0, 0, 0},
        {"P5", 5, 3, 5, 0, 0, 0, 0},
    };
    int n = sizeof p / sizeof p[0];
    for (int i = 0; i < n; i++) {
        p[i].remaining = p[i].burst;
        p[i].effective = p[i].priority;
    }

    int timeline[MAXT], time = 0, finished = 0;
    while (finished < n && time < MAXT) {
        int best = -1;
        for (int i = 0; i < n; i++)
            if (p[i].arrival <= time && p[i].remaining > 0 &&
                (best == -1 || p[i].effective < p[best].effective))
                best = i;
        timeline[time] = best;

        /* aging: every ready process that did not run waits one more tick */
        for (int i = 0; i < n; i++) {
            if (i == best || p[i].arrival > time || p[i].remaining == 0)
                continue;
            if (AGING_INTERVAL > 0 && ++p[i].waited % AGING_INTERVAL == 0 &&
                p[i].effective > 0)
                p[i].effective--;
        }
        if (best != -1 && --p[best].remaining == 0) {
            p[best].completion = time + 1;
            finished++;
        }
        time++;
    }

    printf("Gantt chart:\n|");
    for (int t = 0; t < time; t++)
        if (t == 0 || timeline[t] != timeline[t - 1])
            printf("  %-4s|", timeline[t] < 0 ? "idle" : p[timeline[t]].name);
    printf("\n0");
    for (int t = 1; t <= time; t++)
        if (t == time || timeline[t] != timeline[t - 1])
            printf("%7d", t);
    printf("\n\n");

    double tat = 0, wt = 0;
    printf("Process  AT  BT  PR  CT  TAT  WT\n");
    for (int i = 0; i < n; i++) {
        int t = p[i].completion - p[i].arrival;
        int w = t - p[i].burst;
        tat += t;
        wt += w;
        printf("%-7s %3d %3d %3d %3d %4d %3d\n", p[i].name, p[i].arrival,
               p[i].burst, p[i].priority, p[i].completion, t, w);
    }
    printf("\nAverage turnaround time = %.2f\n", tat / n);
    printf("Average waiting time    = %.2f\n", wt / n);
    return 0;
}
