/* Course: CSC485 Real Time Systems
 * Unit 3: Dynamic-priority scheduling - Earliest Deadline First
 * EDF is optimal on one processor: implicit-deadline tasks are schedulable
 * iff U <= 1. Simulates EDF over the hyperperiod for a set that RM cannot
 * schedule, showing that EDF meets every deadline.
 * Build: gcc -Wall -Wextra -std=c11 rts_edf_scheduling.c -o rts_edf_scheduling
 * Run:   ./rts_edf_scheduling
 */
#include <stdio.h>

struct task { const char *name; int exec, period; int remaining, abs_deadline; };

static int gcd(int a, int b) { return b ? gcd(b, a % b) : a; }

static int simulate(struct task *t, int n, int edf) {
    int H = 1, misses = 0;
    for (int i = 0; i < n; i++) H = H / gcd(H, t[i].period) * t[i].period;
    for (int i = 0; i < n; i++) t[i].remaining = 0;

    printf("  %s: ", edf ? "EDF" : "RM ");
    for (int time = 0; time < H; time++) {
        for (int i = 0; i < n; i++)
            if (time % t[i].period == 0) {
                if (t[i].remaining > 0) misses++;
                t[i].remaining = t[i].exec;
                t[i].abs_deadline = time + t[i].period;
            }
        int run = -1;
        for (int i = 0; i < n; i++) {
            if (t[i].remaining == 0) continue;
            int key = edf ? t[i].abs_deadline : t[i].period;
            int best = run < 0 ? 0 : (edf ? t[run].abs_deadline : t[run].period);
            if (run < 0 || key < best) run = i;
        }
        putchar(run < 0 ? '.' : '1' + run);
        if (run >= 0) t[run].remaining--;
    }
    for (int i = 0; i < n; i++) if (t[i].remaining > 0) misses++;
    printf("   deadline misses: %d\n", misses);
    return misses;
}

int main(void) {
    struct task t[] = {{"T1", 2, 5, 0, 0}, {"T2", 4, 7, 0, 0}};
    int n = 2;
    double U = 0;
    for (int i = 0; i < n; i++) U += (double)t[i].exec / t[i].period;
    printf("Tasks: T1(e=2,p=5) T2(e=4,p=7)\nU = %.3f -> EDF test U <= 1: %s\n\n", U,
           U <= 1 ? "SCHEDULABLE" : "NOT schedulable");
    printf("Timelines over the hyperperiod (digit = task, . = idle):\n");
    simulate(t, n, 0);
    simulate(t, n, 1);

    struct task over[] = {{"T1", 3, 5, 0, 0}, {"T2", 4, 7, 0, 0}};
    printf("\nOverloaded set T1(3,5) T2(4,7), U = %.3f > 1:\n", 3.0 / 5 + 4.0 / 7);
    simulate(over, 2, 1);
    return 0;
}
