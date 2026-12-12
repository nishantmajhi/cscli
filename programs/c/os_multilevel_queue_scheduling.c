/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Multiple queues (multilevel feedback queue)
 * Three queues: Q0 (RR, quantum 2), Q1 (RR, quantum 4), Q2 (FCFS). New
 * processes enter Q0; a process that uses its whole quantum is demoted to
 * the next lower queue. A higher queue always has priority over lower ones
 * (checked at the end of each slice).
 * Build: gcc -Wall -Wextra -std=c11 os_multilevel_queue_scheduling.c -o os_multilevel_queue_scheduling
 * Run:   ./os_multilevel_queue_scheduling
 */
#include <stdio.h>

#define LEVELS 3
#define MAXQ 64

struct process {
    char name[4];
    int arrival, burst, remaining, completion;
};

static int q[LEVELS][MAXQ], qf[LEVELS], qr[LEVELS];
static void push(int lvl, int i) { q[lvl][qr[lvl]++ % MAXQ] = i; }
static int empty(int lvl) { return qf[lvl] == qr[lvl]; }
static int pop(int lvl) { return q[lvl][qf[lvl]++ % MAXQ]; }

int main(void) {
    struct process p[] = {
        {"P1", 0, 7, 0, 0},
        {"P2", 1, 3, 0, 0},
        {"P3", 2, 12, 0, 0},
        {"P4", 5, 2, 0, 0},
        {"P5", 9, 5, 0, 0},
    };
    int n = sizeof p / sizeof p[0];
    int quantum[LEVELS] = {2, 4, 1000}; /* Q2 behaves as FCFS */
    int added[16] = {0};

    for (int i = 0; i < n; i++)
        p[i].remaining = p[i].burst;

    int time = 0, finished = 0;
    printf("Time  Queue  Process  Runs\n");
    while (finished < n) {
        for (int i = 0; i < n; i++)          /* admit arrivals into Q0 */
            if (!added[i] && p[i].arrival <= time) {
                push(0, i);
                added[i] = 1;
            }
        int lvl = 0;
        while (lvl < LEVELS && empty(lvl))
            lvl++;
        if (lvl == LEVELS) {                  /* nothing ready */
            time++;
            continue;
        }
        int cur = pop(lvl);
        int run = p[cur].remaining < quantum[lvl] ? p[cur].remaining : quantum[lvl];
        printf("%4d   Q%d     %-4s    %d\n", time, lvl, p[cur].name, run);
        time += run;
        p[cur].remaining -= run;

        for (int i = 0; i < n; i++)          /* arrivals during the slice */
            if (!added[i] && p[i].arrival <= time) {
                push(0, i);
                added[i] = 1;
            }
        if (p[cur].remaining == 0) {
            p[cur].completion = time;
            finished++;
        } else {
            int next = lvl < LEVELS - 1 ? lvl + 1 : lvl; /* demote */
            push(next, cur);
        }
    }

    double tat = 0, wt = 0;
    printf("\nProcess  AT  BT  CT  TAT  WT\n");
    for (int i = 0; i < n; i++) {
        int t = p[i].completion - p[i].arrival, w = t - p[i].burst;
        tat += t;
        wt += w;
        printf("%-7s %3d %3d %3d %4d %3d\n", p[i].name, p[i].arrival, p[i].burst,
               p[i].completion, t, w);
    }
    printf("\nAverage turnaround time = %.2f\n", tat / n);
    printf("Average waiting time    = %.2f\n", wt / n);
    return 0;
}
