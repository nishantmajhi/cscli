/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Shortest Remaining Time Next (preemptive SJF)
 * Simulated one time unit at a time: at every tick the arrived process with
 * the least remaining time runs, so a newly arrived short job preempts the
 * running one. Prints the Gantt chart, per-process times and averages.
 * Build: gcc -Wall -Wextra -std=c11 os_srtf_scheduling.c -o os_srtf_scheduling
 * Run:   ./os_srtf_scheduling
 */
#include <stdio.h>

#define MAXT 200

struct process {
    char name[4];
    int arrival, burst, remaining;
    int first_run, completion, turnaround, waiting, response;
};

int main(void) {
    struct process p[] = {
        {"P1", 0, 8, 0, -1, 0, 0, 0, 0},
        {"P2", 1, 4, 0, -1, 0, 0, 0, 0},
        {"P3", 2, 9, 0, -1, 0, 0, 0, 0},
        {"P4", 3, 5, 0, -1, 0, 0, 0, 0},
    };
    int n = sizeof p / sizeof p[0];
    for (int i = 0; i < n; i++)
        p[i].remaining = p[i].burst;

    int timeline[MAXT];          /* which process ran in each time unit */
    int time = 0, finished = 0;
    while (finished < n && time < MAXT) {
        int best = -1;
        for (int i = 0; i < n; i++)
            if (p[i].arrival <= time && p[i].remaining > 0 &&
                (best == -1 || p[i].remaining < p[best].remaining))
                best = i;
        timeline[time] = best;   /* -1 means idle */
        if (best != -1) {
            if (p[best].first_run < 0)
                p[best].first_run = time;
            if (--p[best].remaining == 0) {
                p[best].completion = time + 1;
                finished++;
            }
        }
        time++;
    }

    /* compress the timeline into Gantt chart blocks */
    printf("Gantt chart:\n|");
    for (int t = 0; t < time; t++)
        if (t == 0 || timeline[t] != timeline[t - 1])
            printf("  %-4s|", timeline[t] < 0 ? "idle" : p[timeline[t]].name);
    printf("\n0");
    for (int t = 1; t <= time; t++)
        if (t == time || timeline[t] != timeline[t - 1])
            printf("%7d", t);
    printf("\n\n");

    double tat = 0, wt = 0, rt = 0;
    printf("Process  AT  BT  CT  TAT  WT  RT\n");
    for (int i = 0; i < n; i++) {
        p[i].turnaround = p[i].completion - p[i].arrival;
        p[i].waiting = p[i].turnaround - p[i].burst;
        p[i].response = p[i].first_run - p[i].arrival;
        tat += p[i].turnaround;
        wt += p[i].waiting;
        rt += p[i].response;
        printf("%-7s %3d %3d %3d %4d %3d %3d\n", p[i].name, p[i].arrival, p[i].burst,
               p[i].completion, p[i].turnaround, p[i].waiting, p[i].response);
    }
    printf("\nAverage turnaround time = %.2f\n", tat / n);
    printf("Average waiting time    = %.2f\n", wt / n);
    printf("Average response time   = %.2f\n", rt / n);
    return 0;
}
