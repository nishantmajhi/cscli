/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Mutual exclusion with a mutex
 * The same two-thread counter as os_race_condition.c, but the critical
 * section is protected by pthread_mutex_lock/unlock, so no update is lost.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_mutex_lock.c -o os_mutex_lock
 * Run:   ./os_mutex_lock
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdio.h>

#define ITERATIONS 1000000

static long counter = 0;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;

static void *increment(void *arg) {
    (void)arg;
    for (int i = 0; i < ITERATIONS; i++) {
        pthread_mutex_lock(&lock);   /* entry section    */
        counter++;                   /* critical section */
        pthread_mutex_unlock(&lock); /* exit section     */
    }
    return NULL;
}

int main(void) {
    pthread_t a, b;
    pthread_create(&a, NULL, increment, NULL);
    pthread_create(&b, NULL, increment, NULL);
    pthread_join(a, NULL);
    pthread_join(b, NULL);

    printf("Expected counter = %d\n", 2 * ITERATIONS);
    printf("Actual counter   = %ld\n", counter);
    pthread_mutex_destroy(&lock);
    return 0;
}
