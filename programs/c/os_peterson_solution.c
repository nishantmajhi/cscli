/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Peterson's solution (busy waiting)
 * Two threads use Peterson's algorithm (flag[] + turn) to protect a shared
 * counter. C11 sequentially consistent atomics are used so the compiler and
 * CPU do not reorder the loads/stores the algorithm depends on.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_peterson_solution.c -o os_peterson_solution
 * Run:   ./os_peterson_solution
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>

#define ITERATIONS 200000

static atomic_int flag[2]; /* flag[i] = 1: thread i wants to enter */
static atomic_int turn;    /* whose turn it is to wait */
static long counter = 0;

static void enter_region(int self) {
    int other = 1 - self;
    atomic_store(&flag[self], 1);
    atomic_store(&turn, other); /* politely give the other thread priority */
    while (atomic_load(&flag[other]) && atomic_load(&turn) == other)
        ; /* busy wait */
}

static void leave_region(int self) {
    atomic_store(&flag[self], 0);
}

static void *worker(void *arg) {
    int self = *(int *)arg;
    for (int i = 0; i < ITERATIONS; i++) {
        enter_region(self);
        counter++; /* critical section */
        leave_region(self);
    }
    return NULL;
}

int main(void) {
    pthread_t t[2];
    int id[2] = {0, 1};
    for (int i = 0; i < 2; i++)
        pthread_create(&t[i], NULL, worker, &id[i]);
    for (int i = 0; i < 2; i++)
        pthread_join(t[i], NULL);

    printf("Expected counter = %d\n", 2 * ITERATIONS);
    printf("Actual counter   = %ld\n", counter);
    return 0;
}
