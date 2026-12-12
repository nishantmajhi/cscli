/* Course: CSC485 Real Time Systems
 * Unit 3: Periodic activation with a POSIX interval timer
 * timer_create() + timer_settime() deliver a signal every period; the task
 * waits for it with sigwait(), so activation is driven by the clock rather
 * than by sleeping. Timer overruns (missed expirations) are reported.
 * Build: gcc -Wall -Wextra -std=c11 rts_posix_timer_periodic.c -o rts_posix_timer_periodic
 *        (add -lrt on glibc older than 2.34)
 * Run:   ./rts_posix_timer_periodic [period-ms] [activations]   (default 20 10)
 */
#define _POSIX_C_SOURCE 200809L
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(int argc, char *argv[]) {
    long period_ms = argc > 1 ? atol(argv[1]) : 20;
    int count = argc > 2 ? atoi(argv[2]) : 10;

    /* block the timer signal: we receive it synchronously with sigwait() */
    sigset_t set;
    sigemptyset(&set);
    sigaddset(&set, SIGRTMIN);
    sigprocmask(SIG_BLOCK, &set, NULL);

    struct sigevent sev = {0};
    sev.sigev_notify = SIGEV_SIGNAL;
    sev.sigev_signo = SIGRTMIN;
    timer_t timer;
    if (timer_create(CLOCK_MONOTONIC, &sev, &timer) != 0) { perror("timer_create"); return 1; }

    struct itimerspec its;
    its.it_value.tv_sec = period_ms / 1000;                 /* first expiry */
    its.it_value.tv_nsec = (period_ms % 1000) * 1000000L;
    its.it_interval = its.it_value;                         /* then every period */
    timer_settime(timer, 0, &its, NULL);

    struct timespec t0, t;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int k = 1; k <= count; k++) {
        int sig;
        sigwait(&set, &sig);                                /* wait for the next tick */
        clock_gettime(CLOCK_MONOTONIC, &t);
        double ms = (t.tv_sec - t0.tv_sec) * 1e3 + (t.tv_nsec - t0.tv_nsec) / 1e6;
        int over = timer_getoverrun(timer);
        printf("activation %2d at %8.3f ms (ideal %4ld ms)%s\n", k, ms, k * period_ms,
               over > 0 ? "  OVERRUN" : "");
    }
    timer_delete(timer);
    return 0;
}
