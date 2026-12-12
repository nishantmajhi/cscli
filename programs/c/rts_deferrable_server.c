/* Course: CSC485 Real Time Systems
 * Unit 4: Aperiodic task scheduling - deferrable server
 * Unlike the polling server, a deferrable server keeps its budget for the
 * whole period, so an aperiodic job arriving in the middle of a period is
 * served at once (at the server's high priority). The budget is replenished
 * to es at every multiple of ps.
 * Build: gcc -Wall -Wextra -std=c11 rts_deferrable_server.c -o rts_deferrable_server
 * Run:   ./rts_deferrable_server
 */
#include <stdio.h>

#define T 30
#define NA 3

int main(void) {
    int pe[2] = {1, 2}, pp[2] = {4, 8}, rem[2] = {0, 0};   /* T1(1,4), T2(2,8) */
    int ps = 5, es = 1, budget = 0;                        /* server (1,5): highest priority here */
    int arr[NA] = {2, 9, 13}, ex[NA] = {2, 1, 2}, left[NA], fin[NA];
    for (int i = 0; i < NA; i++) left[i] = ex[i], fin[i] = -1;

    printf("Deferrable server Ds=(e=%d, p=%d) at the highest priority; T1(1,4) T2(2,8)\n", es, ps);
    printf(" t  budget  runs\n");
    for (int t = 0; t < T; t++) {
        if (t % ps == 0) budget = es;                      /* replenish, even if unused */
        for (int i = 0; i < 2; i++) if (t % pp[i] == 0) rem[i] = pe[i];
        int pending = -1;
        for (int i = 0; i < NA; i++) if (arr[i] <= t && left[i] > 0) { pending = i; break; }

        const char *who = "idle";
        int b = budget;
        if (pending >= 0 && budget > 0) {                  /* served as soon as it arrives */
            budget--;
            who = "server (aperiodic)";
            if (--left[pending] == 0) fin[pending] = t + 1;
        } else if (rem[0] > 0) { rem[0]--; who = "T1"; }
        else if (rem[1] > 0) { rem[1]--; who = "T2"; }
        printf("%2d  %6d  %s\n", t, b, who);
    }
    for (int i = 0; i < NA; i++)
        printf("A%d: arrives %2d, needs %d, finishes %2d, response %d\n", i + 1, arr[i], ex[i], fin[i],
               fin[i] - arr[i]);
    printf("Note: the deferred budget can execute back-to-back across a period boundary,\n"
           "which can hurt lower-priority tasks more than a periodic task would.\n");
    return 0;
}
