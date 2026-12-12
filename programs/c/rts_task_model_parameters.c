/* Course: CSC485 Real Time Systems
 * Unit 2: Reference Model of Real Time System - periodic task model
 * For periodic tasks T = (phase, period p, execution e, relative deadline D)
 * computes utilization u = e/p, density e/min(D,p), the hyperperiod
 * H = lcm(periods), and lists every job's release time and absolute
 * deadline in the first hyperperiod.
 * Build: gcc -Wall -Wextra -std=c11 rts_task_model_parameters.c -o rts_task_model_parameters
 * Run:   ./rts_task_model_parameters
 */
#include <stdio.h>

struct task { const char *name; int phase, period, exec, deadline; };

static int gcd(int a, int b) { return b == 0 ? a : gcd(b, a % b); }
static int lcm(int a, int b) { return a / gcd(a, b) * b; }

int main(void) {
    struct task t[] = {
        {"T1", 0, 4, 1, 4},
        {"T2", 1, 5, 2, 4},   /* deadline shorter than period */
        {"T3", 0, 10, 2, 10},
    };
    int n = sizeof t / sizeof t[0];

    int H = 1;
    double U = 0, density = 0;
    printf("Task  phase  p   e   D    u=e/p   e/min(D,p)\n");
    for (int i = 0; i < n; i++) {
        double u = (double)t[i].exec / t[i].period;
        int dmin = t[i].deadline < t[i].period ? t[i].deadline : t[i].period;
        double d = (double)t[i].exec / dmin;
        U += u;
        density += d;
        H = lcm(H, t[i].period);
        printf("%-4s  %5d  %2d  %2d  %2d   %.3f   %.3f\n", t[i].name, t[i].phase,
               t[i].period, t[i].exec, t[i].deadline, u, d);
    }
    printf("\nTotal utilization U = %.3f, total density = %.3f\n", U, density);
    printf("Hyperperiod H = lcm of periods = %d\n", H);

    printf("\nJobs in [0, %d):\n", H);
    for (int i = 0; i < n; i++) {
        printf("%s:", t[i].name);
        for (int k = 0, r = t[i].phase; r < H; k++, r += t[i].period)
            printf("  J%d,%d r=%d d=%d", i + 1, k + 1, r, r + t[i].deadline);
        printf("\n");
    }
    int jobs = 0;
    for (int i = 0; i < n; i++) jobs += (H - t[i].phase + t[i].period - 1) / t[i].period;
    printf("Total jobs per hyperperiod = %d\n", jobs);
    return 0;
}
