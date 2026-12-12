/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Interactive scheduling: Round Robin
 * Processes are kept in a FIFO ready queue; each runs for at most one time
 * quantum and then goes to the back of the queue. Processes that arrive
 * during a quantum are queued before the preempted process.
 * Build: gcc -Wall -Wextra -std=c11 os_round_robin_scheduling.c -o os_round_robin_scheduling
 * Run:   ./os_round_robin_scheduling   (enter the quantum when prompted, e.g. 2)
 */
#include <stdio.h>

#define MAXQ 256

struct process {
    char name[4];
    int arrival, burst, remaining, completion, first_run;
};

int main(void) {
    struct process p[] = {
        {"P1", 0, 5, 0, 0, -1},
        {"P2", 1, 4, 0, 0, -1},
        {"P3", 2, 2, 0, 0, -1},
        {"P4", 4, 1, 0, 0, -1},
        {"P5", 6, 3, 0, 0, -1},
    };
    int n = sizeof p / sizeof p[0];
    int quantum = 2;

    printf("Enter time quantum [default 2]: ");
    if (scanf("%d", &quantum) != 1 || quantum <= 0)
        quantum = 2;
    printf("\nTime quantum = %d\n", quantum);

    for (int i = 0; i < n; i++)
        p[i].remaining = p[i].burst;

    int queue[MAXQ], front = 0, rear = 0;   /* simple circular queue */
    int added[16] = {0};
    int g_proc[MAXQ], g_end[MAXQ], g = 0;   /* Gantt chart blocks */
    int time = 0, finished = 0;

    /* processes are listed in arrival order, so enqueue the ones at time 0 */
    for (int i = 0; i < n; i++)
        if (p[i].arrival <= time && !added[i]) {
            queue[rear++ % MAXQ] = i;
            added[i] = 1;
        }

    while (finished < n) {
        if (front == rear) {                /* queue empty: CPU idle */
            for (int i = 0; i < n; i++)
                if (!added[i]) { time = p[i].arrival; break; }
            g_proc[g] = -1;
            g_end[g++] = time;
            for (int i = 0; i < n; i++)
                if (p[i].arrival <= time && !added[i]) {
                    queue[rear++ % MAXQ] = i;
                    added[i] = 1;
                }
            continue;
        }

        int cur = queue[front++ % MAXQ];
        if (p[cur].first_run < 0)
            p[cur].first_run = time;
        int run = p[cur].remaining < quantum ? p[cur].remaining : quantum;
        time += run;
        p[cur].remaining -= run;
        g_proc[g] = cur;
        g_end[g++] = time;

        /* newly arrived processes join the queue first ... */
        for (int i = 0; i < n; i++)
            if (p[i].arrival <= time && !added[i]) {
                queue[rear++ % MAXQ] = i;
                added[i] = 1;
            }
        /* ... then the preempted process goes to the back */
        if (p[cur].remaining > 0)
            queue[rear++ % MAXQ] = cur;
        else {
            p[cur].completion = time;
            finished++;
        }
    }

    printf("Gantt chart:\n|");
    for (int i = 0; i < g; i++)
        printf(" %-4s|", g_proc[i] < 0 ? "idle" : p[g_proc[i]].name);
    printf("\n0");
    for (int i = 0; i < g; i++)
        printf("%6d", g_end[i]);
    printf("\n\n");

    double tat = 0, wt = 0, rt = 0;
    printf("Process  AT  BT  CT  TAT  WT  RT\n");
    for (int i = 0; i < n; i++) {
        int t = p[i].completion - p[i].arrival;
        int w = t - p[i].burst;
        int r = p[i].first_run - p[i].arrival;
        tat += t; wt += w; rt += r;
        printf("%-7s %3d %3d %3d %4d %3d %3d\n", p[i].name, p[i].arrival,
               p[i].burst, p[i].completion, t, w, r);
    }
    printf("\nAverage turnaround time = %.2f\n", tat / n);
    printf("Average waiting time    = %.2f\n", wt / n);
    printf("Average response time   = %.2f\n", rt / n);
    return 0;
}
