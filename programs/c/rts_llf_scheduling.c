/* Course: CSC485 Real Time Systems
 * Unit 3: Dynamic-priority scheduling - Least Laxity First (LLF / LST)
 * Laxity (slack) = absolute deadline - current time - remaining execution.
 * At every time unit the job with the smallest laxity runs. Like EDF it is
 * optimal on one processor, but it may cause many context switches.
 * Build: gcc -Wall -Wextra -std=c11 rts_llf_scheduling.c -o rts_llf_scheduling
 * Run:   ./rts_llf_scheduling
 */
#include <stdio.h>

struct task { const char *name; int exec, period; int remaining, abs_deadline; };

int main(void) {
    struct task t[] = {{"T1", 2, 6, 0, 0}, {"T2", 2, 8, 0, 0}, {"T3", 3, 12, 0, 0}};
    int n = 3, H = 24, misses = 0, switches = 0, last = -2;

    printf("Tasks T1(2,6) T2(2,8) T3(3,12), hyperperiod %d\n\n time  laxities (T1 T2 T3)  runs\n", H);
    for (int time = 0; time < H; time++) {
        for (int i = 0; i < n; i++)
            if (time % t[i].period == 0) {
                if (t[i].remaining > 0) misses++;
                t[i].remaining = t[i].exec;
                t[i].abs_deadline = time + t[i].period;
            }
        int run = -1, best = 0;
        printf(" %4d  ", time);
        for (int i = 0; i < n; i++) {
            if (t[i].remaining == 0) { printf("   - "); continue; }
            int laxity = t[i].abs_deadline - time - t[i].remaining;
            printf("%4d ", laxity);
            if (run < 0 || laxity < best) { run = i; best = laxity; }
        }
        printf("      %s\n", run < 0 ? "idle" : t[run].name);
        if (run != last) switches++;
        last = run;
        if (run >= 0) t[run].remaining--;
    }
    printf("\nDeadline misses: %d, schedule changes: %d\n", misses, switches - 1);
    return 0;
}
