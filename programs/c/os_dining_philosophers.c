/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Classical IPC: Dining Philosophers
 * Tanenbaum's solution: each philosopher has a state (THINKING, HUNGRY,
 * EATING) and a semaphore; a philosopher may eat only if neither neighbour
 * is eating. This avoids deadlock (no one holds one fork waiting for another).
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_dining_philosophers.c -o os_dining_philosophers
 * Run:   ./os_dining_philosophers
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <semaphore.h>
#include <stdio.h>
#include <time.h>

#define N 5
#define MEALS 3
#define LEFT(i)  (((i) + N - 1) % N)
#define RIGHT(i) (((i) + 1) % N)

enum { THINKING, HUNGRY, EATING };

static int state[N];
static pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER; /* protects state[] */
static sem_t s[N];                                        /* one per philosopher */

static void pause_ms(long ms) {
    struct timespec d = {0, ms * 1000000L};
    nanosleep(&d, NULL);
}

/* philosopher i may start eating if hungry and both neighbours are not eating */
static void test(int i) {
    if (state[i] == HUNGRY && state[LEFT(i)] != EATING && state[RIGHT(i)] != EATING) {
        state[i] = EATING;
        sem_post(&s[i]);
    }
}

static void take_forks(int i) {
    pthread_mutex_lock(&mutex);
    state[i] = HUNGRY;
    printf("Philosopher %d is hungry\n", i);
    test(i);                 /* try to acquire both forks */
    pthread_mutex_unlock(&mutex);
    sem_wait(&s[i]);         /* block if forks were not acquired */
}

static void put_forks(int i) {
    pthread_mutex_lock(&mutex);
    state[i] = THINKING;
    printf("Philosopher %d puts forks down and thinks\n", i);
    test(LEFT(i));           /* neighbours may now be able to eat */
    test(RIGHT(i));
    pthread_mutex_unlock(&mutex);
}

static void *philosopher(void *arg) {
    int i = *(int *)arg;
    for (int m = 1; m <= MEALS; m++) {
        pause_ms(20 + 10 * i);      /* think */
        take_forks(i);
        printf("Philosopher %d is EATING (meal %d)\n", i, m);
        pause_ms(40);               /* eat */
        put_forks(i);
    }
    return NULL;
}

int main(void) {
    pthread_t t[N];
    int id[N];
    for (int i = 0; i < N; i++)
        sem_init(&s[i], 0, 0);
    for (int i = 0; i < N; i++) {
        id[i] = i;
        pthread_create(&t[i], NULL, philosopher, &id[i]);
    }
    for (int i = 0; i < N; i++)
        pthread_join(t[i], NULL);
    printf("All philosophers ate %d meals without deadlock.\n", MEALS);
    return 0;
}
