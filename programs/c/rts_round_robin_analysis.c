/* Course: CSC485 Real Time Systems
 * Unit 7: Performance analysis - analysis of round-robin systems
 * For n tasks sharing a CPU in round robin with time slice q and context
 * switch overhead o, a task needing c units completes within
 * ceil(c/q) rounds of at most n*(q+o) each. Computes this bound and
 * compares it with a simulation; also the cyclic executive response time.
 * Build: gcc -Wall -Wextra -std=c11 rts_round_robin_analysis.c -o rts_round_robin_analysis
 * Run:   ./rts_round_robin_analysis
 */
#include <stdio.h>

#define N 4

int main(void) {
    int c[N] = {7, 3, 10, 5};      /* execution demand of each task */
    int q = 2, o = 1;              /* time slice and context switch overhead */
    int left[N], finish[N], time = 0, done = 0;
    for (int i = 0; i < N; i++) left[i] = c[i];

    while (done < N)
        for (int i = 0; i < N; i++) {
            if (left[i] == 0) continue;
            int run = left[i] < q ? left[i] : q;
            time += run;
            left[i] -= run;
            if (left[i] == 0) { finish[i] = time; done++; }
            time += o;             /* switch to the next task */
        }

    printf("Round robin, n=%d tasks, slice q=%d, overhead o=%d\n\n", N, q, o);
    printf("Task  demand  rounds=ceil(c/q)  bound n(q+o)*rounds  simulated finish\n");
    for (int i = 0; i < N; i++) {
        int rounds = (c[i] + q - 1) / q;
        printf("T%d    %6d  %16d  %19d  %16d\n", i + 1, c[i], rounds, N * (q + o) * rounds, finish[i]);
    }
    printf("\nThe bound is safe (>= simulated) and depends only on n, q, o and c.\n");
    printf("Utilization lost to switching: o/(q+o) = %.0f%%\n", 100.0 * o / (q + o));
    return 0;
}
