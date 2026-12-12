/* Course: CSC485 Real Time Systems
 * Unit 3: Periodic Task Scheduling - RM schedulability (inexact tests)
 * Liu and Layland utilization bound U <= n(2^(1/n) - 1) and the hyperbolic
 * bound prod(u_i + 1) <= 2 for Rate Monotonic scheduling of implicit-deadline
 * tasks. Both are sufficient tests only: failing them does not prove the
 * set unschedulable (use rts_response_time_analysis.c for an exact test).
 * Build: gcc -Wall -Wextra -std=c11 rts_rm_schedulability.c -o rts_rm_schedulability -lm
 * Run:   ./rts_rm_schedulability
 */
#include <math.h>
#include <stdio.h>

struct task { double exec, period; };

static void test(const char *label, const struct task *t, int n) {
    double U = 0, prod = 1;
    for (int i = 0; i < n; i++) {
        double u = t[i].exec / t[i].period;
        U += u;
        prod *= u + 1;
    }
    double bound = n * (pow(2.0, 1.0 / n) - 1);
    printf("\n%s\n  tasks (e,p):", label);
    for (int i = 0; i < n; i++) printf(" (%g,%g)", t[i].exec, t[i].period);
    printf("\n  U = %.4f, Liu-Layland bound for n=%d is %.4f -> %s\n", U, n, bound,
           U <= bound ? "SCHEDULABLE" : "inconclusive");
    printf("  Hyperbolic bound: prod(u+1) = %.4f %s 2 -> %s\n", prod, prod <= 2 ? "<=" : ">",
           prod <= 2 ? "SCHEDULABLE" : "inconclusive");
    if (U > 1) printf("  U > 1: NOT schedulable by any algorithm\n");
}

int main(void) {
    printf("Liu-Layland bound n(2^(1/n)-1):");
    for (int n = 1; n <= 6; n++) printf("  n=%d: %.3f", n, n * (pow(2.0, 1.0 / n) - 1));
    printf("  n->inf: ln 2 = %.3f\n", log(2.0));

    struct task a[] = {{1, 4}, {1, 5}, {2, 10}};
    struct task b[] = {{2, 4}, {1, 5}, {1, 10}};     /* fails LL, passes hyperbolic */
    struct task c[] = {{2, 4}, {2, 8}, {2, 8}};      /* harmonic periods, U = 1 */
    struct task d[] = {{3, 5}, {2, 4}};
    test("Set A", a, 3);
    test("Set B", b, 3);
    test("Set C (harmonic periods: RM schedulable up to U = 1)", c, 3);
    test("Set D", d, 2);
    return 0;
}
