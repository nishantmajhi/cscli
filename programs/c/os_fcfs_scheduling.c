/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Batch scheduling: First-Come First-Served
 * Non-preemptive FCFS with arrival times. Prints a Gantt chart, the
 * completion/turnaround/waiting time of each process and the averages.
 * Build: gcc -Wall -Wextra -std=c11 os_fcfs_scheduling.c -o os_fcfs_scheduling
 * Run:   ./os_fcfs_scheduling   (edit the process table in main for other data)
 */
#include <stdio.h>

struct process {
    char name[4];
    int arrival, burst;
    int start, completion, turnaround, waiting;
};

int main(void) {
    struct process p[] = {
        {"P1", 0, 5, 0, 0, 0, 0},
        {"P2", 1, 3, 0, 0, 0, 0},
        {"P3", 2, 8, 0, 0, 0, 0},
        {"P4", 3, 6, 0, 0, 0, 0},
        {"P5", 12, 2, 0, 0, 0, 0},
    };
    int n = sizeof p / sizeof p[0];

    /* FCFS = serve in order of arrival: sort by arrival time (stable) */
    for (int i = 1; i < n; i++) {
        struct process key = p[i];
        int j = i - 1;
        while (j >= 0 && p[j].arrival > key.arrival) {
            p[j + 1] = p[j];
            j--;
        }
        p[j + 1] = key;
    }

    int time = 0;
    double total_tat = 0, total_wt = 0;
    for (int i = 0; i < n; i++) {
        if (time < p[i].arrival)
            time = p[i].arrival;          /* CPU idle until the process arrives */
        p[i].start = time;
        time += p[i].burst;
        p[i].completion = time;
        p[i].turnaround = p[i].completion - p[i].arrival; /* TAT = CT - AT */
        p[i].waiting = p[i].turnaround - p[i].burst;      /* WT  = TAT - BT */
        total_tat += p[i].turnaround;
        total_wt += p[i].waiting;
    }

    /* Gantt chart */
    printf("Gantt chart:\n|");
    for (int i = 0; i < n; i++) {
        if (i > 0 && p[i].start > p[i - 1].completion)
            printf(" idle |");
        printf("  %s  |", p[i].name);
    }
    printf("\n%d", p[0].start);
    for (int i = 0; i < n; i++) {
        if (i > 0 && p[i].start > p[i - 1].completion)
            printf("%7d", p[i].start);
        printf("%7d", p[i].completion);
    }
    printf("\n\n");

    printf("Process  AT  BT  CT  TAT  WT\n");
    for (int i = 0; i < n; i++)
        printf("%-7s %3d %3d %3d %4d %3d\n", p[i].name, p[i].arrival,
               p[i].burst, p[i].completion, p[i].turnaround, p[i].waiting);
    printf("\nAverage turnaround time = %.2f\n", total_tat / n);
    printf("Average waiting time    = %.2f\n", total_wt / n);
    return 0;
}
