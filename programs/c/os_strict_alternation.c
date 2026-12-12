/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Strict alternation (busy waiting)
 * Two threads take turns using a shared "turn" variable. Mutual exclusion
 * holds, but a thread must wait for the other even if the other does not
 * want to enter (violates the progress condition).
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_strict_alternation.c -o os_strict_alternation
 * Run:   ./os_strict_alternation
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>

#define ROUNDS 5

static atomic_int turn = 0; /* 0: thread A may enter, 1: thread B may enter */

static void *process(void *arg) {
    int self = *(int *)arg;
    for (int i = 0; i < ROUNDS; i++) {
        while (atomic_load(&turn) != self)
            ; /* busy wait for our turn */
        printf("Thread %c in critical section (round %d)\n", 'A' + self, i + 1);
        atomic_store(&turn, 1 - self); /* hand the turn to the other thread */
        /* non-critical section would go here */
    }
    return NULL;
}

int main(void) {
    pthread_t t[2];
    int id[2] = {0, 1};
    for (int i = 0; i < 2; i++)
        pthread_create(&t[i], NULL, process, &id[i]);
    for (int i = 0; i < 2; i++)
        pthread_join(t[i], NULL);
    printf("Output strictly alternates A, B, A, B, ...\n");
    return 0;
}
