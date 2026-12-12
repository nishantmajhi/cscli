/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Test and Set Lock (TSL) spinlock
 * atomic_flag_test_and_set() atomically sets a flag and returns its old
 * value, exactly like the TSL instruction. A thread spins until it sees the
 * old value was 0 (lock was free).
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_test_and_set_lock.c -o os_test_and_set_lock
 * Run:   ./os_test_and_set_lock
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>

#define THREADS 4
#define ITERATIONS 200000

static atomic_flag lock = ATOMIC_FLAG_INIT;
static long counter = 0;

static void acquire(void) {
    while (atomic_flag_test_and_set(&lock))
        ; /* old value was 1: someone holds the lock, keep spinning */
}

static void release(void) {
    atomic_flag_clear(&lock); /* MOVE LOCK, #0 */
}

static void *worker(void *arg) {
    (void)arg;
    for (int i = 0; i < ITERATIONS; i++) {
        acquire();
        counter++;
        release();
    }
    return NULL;
}

int main(void) {
    pthread_t t[THREADS];
    for (int i = 0; i < THREADS; i++)
        pthread_create(&t[i], NULL, worker, NULL);
    for (int i = 0; i < THREADS; i++)
        pthread_join(t[i], NULL);
    printf("Expected counter = %d\n", THREADS * ITERATIONS);
    printf("Actual counter   = %ld\n", counter);
    return 0;
}
