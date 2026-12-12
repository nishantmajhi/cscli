/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Race condition and critical section
 * Two threads increment a shared counter without synchronization. Because
 * "counter++" is a load-add-store sequence, updates are lost and the final
 * value is usually less than expected. Compare with os_mutex_lock.c.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_race_condition.c -o os_race_condition
 * Run:   ./os_race_condition
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdio.h>

#define ITERATIONS 1000000

static volatile long counter = 0; /* shared data, NOT protected */

static void *increment(void *arg) {
    (void)arg;
    for (int i = 0; i < ITERATIONS; i++) {
        long tmp = counter; /* read   */
        tmp = tmp + 1;      /* modify */
        counter = tmp;      /* write: another thread may have written meanwhile */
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
    if (counter != 2 * ITERATIONS)
        printf("Lost updates     = %ld  <- race condition!\n",
               2L * ITERATIONS - counter);
    else
        printf("No lost updates this run (try again; the race is timing dependent)\n");
    return 0;
}
