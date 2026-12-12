/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Batch scheduling: Shortest Job First
 * Non-preemptive SJF: whenever the CPU becomes free, run the arrived
 * process with the smallest burst time (ties broken by arrival).
 * Build: gcc -Wall -Wextra -std=c11 os_sjf_scheduling.c -o os_sjf_scheduling
 * Run:   ./os_sjf_scheduling
 */
#include <stdio.h>

struct process {
    char name[4];
    int arrival, burst;
    int completion, turnaround, waiting, done;
};

int main(void) {
    struct process p[] = {
        {"P1", 0, 7, 0, 0, 0, 0},
        {"P2", 2, 4, 0, 0, 0, 0},
        {"P3", 4, 1, 0, 0, 0, 0},
        {"P4", 5, 4, 0, 0, 0, 0},
        {"P5", 6, 2, 0, 0, 0, 0},
    };
    int n = sizeof p / sizeof p[0];
    int order[16], starts[16], ends[16], slots = 0;

    int time = 0, finished = 0;
    while (finished < n) {
        int best = -1;
        for (int i = 0; i < n; i++) {
            if (p[i].done || p[i].arrival > time)
                continue;
            if (best == -1 || p[i].burst < p[best].burst ||
                (p[i].burst == p[best].burst && p[i].arrival < p[best].arrival))
                best = i;
        }
        if (best == -1) {            /* nothing has arrived: CPU idle */
            int next = -1;
            for (int i = 0; i < n; i++)
                if (!p[i].done && (next == -1 || p[i].arrival < p[next].arrival))
                    next = i;
            order[slots] = -1;
            starts[slots] = time;
            ends[slots++] = p[next].arrival;
            time = p[next].arrival;
            continue;
        }
        order[slots] = best;
        starts[slots] = time;
        time += p[best].burst;       /* runs to completion (non-preemptive) */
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
    printf("Process  AT  BT  CT  TAT  WT\n");
    for (int i = 0; i < n; i++) {
        printf("%-7s %3d %3d %3d %4d %3d\n", p[i].name, p[i].arrival, p[i].burst,
               p[i].completion, p[i].turnaround, p[i].waiting);
        tat += p[i].turnaround;
        wt += p[i].waiting;
    }
    printf("\nAverage turnaround time = %.2f\n", tat / n);
    printf("Average waiting time    = %.2f\n", wt / n);
    return 0;
}
