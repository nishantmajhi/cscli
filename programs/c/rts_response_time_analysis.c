/* Course: CSC485 Real Time Systems
 * Unit 3 & 7: Exact schedulability test - response time analysis (RM / DM)
 * For fixed priorities, the worst-case response time of task i is the
 * smallest fixed point of R = e_i + sum over higher-priority j of
 * ceil(R / p_j) * e_j (time-demand analysis). Task i is schedulable if
 * R_i <= D_i. Priorities are assigned by RM (period) or DM (deadline).
 * Build: gcc -Wall -Wextra -std=c11 rts_response_time_analysis.c -o rts_response_time_analysis
 * Run:   ./rts_response_time_analysis
 */
#include <stdio.h>

#define N 4

struct task { const char *name; int exec, period, deadline; };

static void analyse(const char *title, struct task *t, int n, int by_deadline) {
    /* sort by priority: shorter period (RM) or shorter deadline (DM) first */
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++) {
            int ki = by_deadline ? t[i].deadline : t[i].period;
            int kj = by_deadline ? t[j].deadline : t[j].period;
            if (kj < ki) { struct task tmp = t[i]; t[i] = t[j]; t[j] = tmp; }
        }

    printf("\n%s\nPrio Task  e   p   D   iterations of R             R    result\n", title);
    int all_ok = 1;
    for (int i = 0; i < n; i++) {
        int R = t[i].exec, prev = 0, steps = 0;
        char iters[64] = "";
        size_t used = 0;
        while (R != prev && R <= t[i].deadline) {
            prev = R;
            R = t[i].exec;
            for (int j = 0; j < i; j++)
                R += ((prev + t[j].period - 1) / t[j].period) * t[j].exec;   /* ceil */
            if (steps++ < 6 && used < sizeof iters - 8)
                used += (size_t)snprintf(iters + used, sizeof iters - used, "%d ", R);
        }
        int ok = R <= t[i].deadline;
        all_ok &= ok;
        printf("%3d  %-4s %2d  %2d  %2d   %-26s %3d  %s\n", i + 1, t[i].name, t[i].exec,
               t[i].period, t[i].deadline, iters, R, ok ? "meets deadline" : "MISSES deadline");
    }
    printf("=> task set is %s under this priority assignment\n", all_ok ? "SCHEDULABLE" : "NOT schedulable");
}

int main(void) {
    struct task set1[N] = {{"T1", 1, 4, 4}, {"T2", 2, 6, 6}, {"T3", 3, 13, 13}, {"T4", 1, 20, 20}};
    analyse("Set 1, Rate Monotonic (U = 0.864, above the LL bound 0.757, yet schedulable)", set1, N, 0);

    /* deadlines shorter than periods: DM succeeds where RM fails */
    struct task set2[3] = {{"T1", 3, 20, 4}, {"T2", 2, 5, 5}, {"T3", 2, 20, 20}};
    struct task copy[3] = {set2[0], set2[1], set2[2]};
    analyse("Set 2, Rate Monotonic", set2, 3, 0);
    analyse("Set 2, Deadline Monotonic", copy, 3, 1);
    return 0;
}
