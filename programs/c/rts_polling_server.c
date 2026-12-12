/* Course: CSC485 Real Time Systems
 * Unit 4: Aperiodic task scheduling - polling server (and background service)
 * A periodic server (period ps, budget es) runs at its RM priority. At the
 * start of each period it serves waiting aperiodic jobs with its budget;
 * if none are waiting, the budget is lost until the next period. Compared
 * with serving aperiodic jobs only in the background (idle time).
 * Here the CPU is lightly loaded, so background service happens to be fast;
 * the server's advantage is a GUARANTEED share (2 units every 5) even when
 * the periodic tasks would leave no idle time.
 * Build: gcc -Wall -Wextra -std=c11 rts_polling_server.c -o rts_polling_server
 * Run:   ./rts_polling_server
 */
#include <stdio.h>

#define T 40
#define NA 3

struct periodic { int exec, period, remaining; };
struct aperiodic { int arrival, exec, remaining, finish; };

static void simulate(int use_server) {
    struct periodic p[2] = {{1, 4, 0}, {2, 8, 0}};      /* T1(1,4), T2(2,8) */
    int ps = 5, es = 2, budget = 0;                      /* polling server (2,5) */
    struct aperiodic a[NA] = {{2, 2, 0, -1}, {9, 1, 0, -1}, {13, 2, 0, -1}};
    for (int i = 0; i < NA; i++) a[i].remaining = a[i].exec;

    printf("%s\n  ", use_server ? "Polling server Ps=(e=2, p=5), priority between T1 and T2"
                                : "Background service (aperiodic jobs only when idle)");
    for (int t = 0; t < T; t++) {
        for (int i = 0; i < 2; i++) if (t % p[i].period == 0) p[i].remaining = p[i].exec;
        int pending = -1;
        for (int i = 0; i < NA; i++)
            if (a[i].arrival <= t && a[i].remaining > 0) { pending = i; break; }
        if (use_server && t % ps == 0)
            budget = pending >= 0 ? es : 0;   /* poll: no work now -> budget lost */

        char c = '.';
        if (p[0].remaining > 0) { p[0].remaining--; c = '1'; }                 /* period 4 */
        else if (use_server && budget > 0 && pending >= 0) {                   /* period 5 */
            budget--; c = 'A';
            if (--a[pending].remaining == 0) a[pending].finish = t + 1;
            if (budget > 0) {                 /* job finished: other pending work may use the rest */
                int more = 0;
                for (int i = 0; i < NA; i++) if (a[i].arrival <= t && a[i].remaining > 0) more = 1;
                if (!more) budget = 0;
            }
        } else if (p[1].remaining > 0) { p[1].remaining--; c = '2'; }          /* period 8 */
        else if (!use_server && pending >= 0) {
            c = 'A';
            if (--a[pending].remaining == 0) a[pending].finish = t + 1;
        }
        putchar(c);
    }
    printf("\n");
    for (int i = 0; i < NA; i++)
        printf("  aperiodic A%d: arrives %2d, needs %d, finishes %2d, response %d\n", i + 1,
               a[i].arrival, a[i].exec, a[i].finish, a[i].finish < 0 ? -1 : a[i].finish - a[i].arrival);
}

int main(void) {
    printf("Periodic tasks T1(e=1,p=4) T2(e=2,p=8); timeline: 1/2 periodic, A aperiodic, . idle\n\n");
    simulate(0);
    printf("\n");
    simulate(1);
    return 0;
}
