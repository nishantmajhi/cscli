/* Course: CSC485 Real Time Systems
 * Unit 6: Priority inheritance with POSIX mutexes (PTHREAD_PRIO_INHERIT)
 * Creates a mutex with the priority-inheritance protocol (and shows the
 * PTHREAD_PRIO_PROTECT ceiling alternative). Three threads L, M, H with
 * SCHED_FIFO priorities 10/20/30 share the mutex as in the classic
 * inversion scenario; the program pins them to one CPU. Real-time priorities
 * need root; otherwise the threads run with normal scheduling and the
 * program still demonstrates the API.
 * Build: gcc -Wall -Wextra -std=c11 -pthread rts_pthread_priority_inheritance.c -o rts_pthread_priority_inheritance
 * Run:   sudo ./rts_pthread_priority_inheritance
 */
#define _GNU_SOURCE
#include <pthread.h>
#include <sched.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

static pthread_mutex_t lock;
static struct timespec t0;

static double now_ms(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (t.tv_sec - t0.tv_sec) * 1e3 + (t.tv_nsec - t0.tv_nsec) / 1e6;
}

static void busy_ms(int ms) {                       /* burn CPU for ms milliseconds */
    double end = now_ms() + ms;
    while (now_ms() < end)
        ;
}

static void sleep_ms(int ms) {
    struct timespec d = {0, ms * 1000000L};
    nanosleep(&d, NULL);
}

static void *low(void *arg) {
    (void)arg;
    pthread_mutex_lock(&lock);
    printf("%6.1f ms  L locked the mutex\n", now_ms());
    busy_ms(30);                                    /* long critical section */
    printf("%6.1f ms  L unlocks\n", now_ms());
    pthread_mutex_unlock(&lock);
    return NULL;
}

static void *medium(void *arg) {
    (void)arg;
    sleep_ms(5);
    printf("%6.1f ms  M starts CPU-bound work\n", now_ms());
    busy_ms(40);
    printf("%6.1f ms  M done\n", now_ms());
    return NULL;
}

static void *high(void *arg) {
    (void)arg;
    sleep_ms(10);
    printf("%6.1f ms  H wants the mutex\n", now_ms());
    pthread_mutex_lock(&lock);
    printf("%6.1f ms  H got the mutex (with inheritance: before M finishes)\n", now_ms());
    pthread_mutex_unlock(&lock);
    return NULL;
}

static int start(pthread_t *t, void *(*fn)(void *), int prio, int rt) {
    pthread_attr_t a;
    pthread_attr_init(&a);
    cpu_set_t cpus;
    CPU_ZERO(&cpus);
    CPU_SET(0, &cpus);                              /* uniprocessor behaviour */
    pthread_attr_setaffinity_np(&a, sizeof cpus, &cpus);
    if (rt) {
        struct sched_param sp = {.sched_priority = prio};
        pthread_attr_setinheritsched(&a, PTHREAD_EXPLICIT_SCHED);
        pthread_attr_setschedpolicy(&a, SCHED_FIFO);
        pthread_attr_setschedparam(&a, &sp);
    }
    int r = pthread_create(t, &a, fn, NULL);
    pthread_attr_destroy(&a);
    return r;
}

int main(void) {
    pthread_mutexattr_t ma;
    pthread_mutexattr_init(&ma);
    if (pthread_mutexattr_setprotocol(&ma, PTHREAD_PRIO_INHERIT) != 0)
        printf("PTHREAD_PRIO_INHERIT not supported\n");
    /* alternative: immediate priority ceiling
     *   pthread_mutexattr_setprotocol(&ma, PTHREAD_PRIO_PROTECT);
     *   pthread_mutexattr_setprioceiling(&ma, 30);                 */
    pthread_mutex_init(&lock, &ma);
    int proto;
    pthread_mutexattr_getprotocol(&ma, &proto);
    printf("Mutex protocol: %s\n", proto == PTHREAD_PRIO_INHERIT ? "PTHREAD_PRIO_INHERIT" : "other");

    /* try real-time priorities; fall back to normal threads without privileges */
    struct sched_param sp = {.sched_priority = 40};
    int rt = pthread_setschedparam(pthread_self(), SCHED_FIFO, &sp) == 0;
    printf("Real-time scheduling: %s\n\n", rt ? "yes (SCHED_FIFO 10/20/30)" :
           "not permitted (run with sudo) - timing below is not real-time");

    clock_gettime(CLOCK_MONOTONIC, &t0);
    pthread_t tl, tm, th;
    if (start(&tl, low, 10, rt) || (sleep_ms(1), start(&tm, medium, 20, rt)) || start(&th, high, 30, rt)) {
        printf("pthread_create failed (try without real-time priorities)\n");
        return 1;
    }
    pthread_join(th, NULL);
    pthread_join(tm, NULL);
    pthread_join(tl, NULL);
    pthread_mutex_destroy(&lock);
    pthread_mutexattr_destroy(&ma);
    return 0;
}
