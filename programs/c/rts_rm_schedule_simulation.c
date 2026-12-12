/* Course: CSC485 Real Time Systems
 * Unit 3: Priority-driven scheduling - Rate Monotonic schedule simulation
 * Simulates preemptive fixed-priority (RM: shorter period = higher
 * priority) scheduling over one hyperperiod in unit time steps, prints the
 * timeline and reports any deadline misses.
 * Build: gcc -Wall -Wextra -std=c11 rts_rm_schedule_simulation.c -o rts_rm_schedule_simulation
 * Run:   ./rts_rm_schedule_simulation
 */
#include <stdio.h>

struct task { const char *name; int exec, period; int remaining, deadline, misses; };

static int gcd(int a, int b) { return b ? gcd(b, a % b) : a; }

static void simulate(struct task *t, int n) {
    int H = 1;
    for (int i = 0; i < n; i++) H = H / gcd(H, t[i].period) * t[i].period;
    for (int i = 0; i < n; i++) t[i].remaining = 0, t[i].misses = 0;

    char timeline[512];
    for (int time = 0; time < H && time < 511; time++) {
        for (int i = 0; i < n; i++)
            if (time % t[i].period == 0) {              /* new job released */
                if (t[i].remaining > 0) {
                    printf("  t=%d: %s missed its deadline!\n", time, t[i].name);
                    t[i].misses++;
                }
                t[i].remaining = t[i].exec;
                t[i].deadline = time + t[i].period;
            }
        int run = -1;                                    /* highest priority ready */
        for (int i = 0; i < n; i++)
            if (t[i].remaining > 0 && (run < 0 || t[i].period < t[run].period)) run = i;
        timeline[time] = run < 0 ? '.' : (char)('1' + run);
        if (run >= 0) t[run].remaining--;
        timeline[time + 1] = '\0';
    }
    for (int i = 0; i < n; i++)
        if (t[i].remaining > 0) { printf("  t=%d: %s missed its deadline!\n", H, t[i].name); t[i].misses++; }

    printf("  Hyperperiod %d. Timeline (digit = task number, . = idle):\n  ", H);
    for (int k = 0; k < H; k += 10) printf("%-10d", k);
    printf("\n  %s\n", timeline);
    int total = 0;
    for (int i = 0; i < n; i++) total += t[i].misses;
    printf("  Deadline misses: %d\n", total);
}

int main(void) {
    struct task a[] = {{"T1", 1, 4, 0, 0, 0}, {"T2", 2, 6, 0, 0, 0}, {"T3", 3, 12, 0, 0, 0}};
    printf("Task set A: T1(1,4) T2(2,6) T3(3,12), U = 0.833\n");
    simulate(a, 3);

    struct task b[] = {{"T1", 2, 5, 0, 0, 0}, {"T2", 4, 7, 0, 0, 0}};
    printf("\nTask set B: T1(2,5) T2(4,7), U = 0.971 (> LL bound 0.828)\n");
    simulate(b, 2);
    return 0;
}
