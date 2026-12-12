/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Non-preemptive priority scheduling
 * When the CPU is free, pick the arrived process with the highest priority
 * (smallest number = highest priority) and run it to completion.
 * Build: gcc -Wall -Wextra -std=c11 os_priority_scheduling.c -o os_priority_scheduling
 * Run:   ./os_priority_scheduling
 */
#include <stdio.h>

struct process {
    char name[4];
    int arrival, burst, priority;
    int completion, turnaround, waiting, done;
};

int main(void) {
    struct process p[] = {
        {"P1", 0, 4, 3, 0, 0, 0, 0},
        {"P2", 1, 3, 1, 0, 0, 0, 0},
        {"P3", 2, 6, 4, 0, 0, 0, 0},
        {"P4", 3, 2, 2, 0, 0, 0, 0},
        {"P5", 4, 5, 1, 0, 0, 0, 0},
    };
    int n = sizeof p / sizeof p[0];
    int order[16], starts[16], ends[16], slots = 0;

    int time = 0, finished = 0;
    while (finished < n) {
        int best = -1;
        for (int i = 0; i < n; i++)
            if (!p[i].done && p[i].arrival <= time &&
                (best == -1 || p[i].priority < p[best].priority ||
                 (p[i].priority == p[best].priority && p[i].arrival < p[best].arrival)))
                best = i;
        if (best == -1) {            /* idle until the next arrival */
            int next = -1;
            for (int i = 0; i < n; i++)
                if (!p[i].done && (next == -1 || p[i].arrival < p[next].arrival))
                    next = i;
            order[slots] = -1;
            starts[slots] = time;
            time = p[next].arrival;
            ends[slots++] = time;
            continue;
        }
        order[slots] = best;
        starts[slots] = time;
        time += p[best].burst;
        ends[slots++] = time;
        p[best].completion = time;
        p[best].turnaround = time - p[best].arrival;
        p[best].waiting = p[best].turnaround - p[best].burst;
        p[best].done = 1;
        finished++;
    }

    printf("Gantt chart:\n|");
    for (int s = 0; s < slots; s++)
        printf("  %-4s|", order[s] < 0 ? "idle" : p[order[s]].name);
    printf("\n%d", starts[0]);
    for (int s = 0; s < slots; s++)
        printf("%7d", ends[s]);
    printf("\n\n");

    double tat = 0, wt = 0;
    printf("Process  AT  BT  PR  CT  TAT  WT\n");
    for (int i = 0; i < n; i++) {
        printf("%-7s %3d %3d %3d %3d %4d %3d\n", p[i].name, p[i].arrival, p[i].burst,
               p[i].priority, p[i].completion, p[i].turnaround, p[i].waiting);
        tat += p[i].turnaround;
        wt += p[i].waiting;
    }
    printf("\nAverage turnaround time = %.2f\n", tat / n);
    printf("Average waiting time    = %.2f\n", wt / n);
    return 0;
}
