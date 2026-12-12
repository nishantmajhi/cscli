/* Course: CSC485 Real Time Systems
 * Unit 2/3: Implementing a periodic task with clock_nanosleep(TIMER_ABSTIME)
 * The task computes its next release as an absolute time on CLOCK_MONOTONIC
 * and sleeps until then, so delays do not accumulate (no drift, unlike a
 * relative sleep). It measures release jitter (actual - ideal wakeup) and
 * reports deadline overruns.
 * Build: gcc -Wall -Wextra -std=c11 rts_periodic_task_nanosleep.c -o rts_periodic_task_nanosleep
 * Run:   ./rts_periodic_task_nanosleep [period-ms] [jobs]   (default 10 50)
 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NSEC_PER_SEC 1000000000L

static void add_ns(struct timespec *t, long ns) {
    t->tv_nsec += ns;
    while (t->tv_nsec >= NSEC_PER_SEC) { t->tv_nsec -= NSEC_PER_SEC; t->tv_sec++; }
}

static long diff_ns(const struct timespec *a, const struct timespec *b) {
    return (a->tv_sec - b->tv_sec) * NSEC_PER_SEC + (a->tv_nsec - b->tv_nsec);
}

/* the "job": some computation */
static volatile double sink;
static void job_body(int k) {
    double x = 0;
    for (int i = 0; i < 20000 + (k % 5) * 5000; i++) x += i * 0.5;
    sink = x;
}

int main(int argc, char *argv[]) {
    long period_ms = argc > 1 ? atol(argv[1]) : 10;
    int jobs = argc > 2 ? atoi(argv[2]) : 50;
    long period = period_ms * 1000000L;

    struct timespec next, start, done;
    clock_gettime(CLOCK_MONOTONIC, &next);
    add_ns(&next, period);                      /* first release one period from now */

    long max_jitter = 0, sum_jitter = 0, max_exec = 0;
    int overruns = 0;
    for (int k = 0; k < jobs; k++) {
        /* sleep until the ABSOLUTE release time; restart if interrupted by a signal */
        while (clock_nanosleep(CLOCK_MONOTONIC, TIMER_ABSTIME, &next, NULL) != 0)
            ;
        clock_gettime(CLOCK_MONOTONIC, &start);
        long jitter = diff_ns(&start, &next);
        job_body(k);
        clock_gettime(CLOCK_MONOTONIC, &done);
        long exec = diff_ns(&done, &start);

        struct timespec deadline = next;
        add_ns(&deadline, period);              /* implicit deadline = next release */
        if (diff_ns(&done, &deadline) > 0) overruns++;

        if (jitter > max_jitter) max_jitter = jitter;
        if (exec > max_exec) max_exec = exec;
        sum_jitter += jitter;
        if (k < 5) printf("job %2d: release jitter %6ld us, execution %5ld us\n", k, jitter / 1000, exec / 1000);
        add_ns(&next, period);                  /* next release: previous + period */
    }
    printf("...\n%d jobs, period %ld ms\n", jobs, period_ms);
    printf("average jitter %ld us, maximum jitter %ld us, maximum execution %ld us\n",
           sum_jitter / jobs / 1000, max_jitter / 1000, max_exec / 1000);
    printf("deadline overruns: %d\n", overruns);
    printf("(run as root with SCHED_FIFO and mlockall to reduce jitter; see rts_sched_fifo_policy.c)\n");
    return 0;
}
