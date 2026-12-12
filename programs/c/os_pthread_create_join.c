/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Threads (POSIX pthreads)
 * Creates several threads that share the process address space, passes each
 * an argument, and collects a return value with pthread_join().
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_pthread_create_join.c -o os_pthread_create_join
 * Run:   ./os_pthread_create_join
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>

#define NUM_THREADS 4

struct task {
    int id;
    int from, to; /* sum the integers in [from, to] */
    long sum;     /* result written by the thread */
};

static void *worker(void *arg) {
    struct task *t = arg;
    t->sum = 0;
    for (int i = t->from; i <= t->to; i++)
        t->sum += i;
    printf("Thread %d summed %d..%d = %ld\n", t->id, t->from, t->to, t->sum);
    return t; /* returned pointer is delivered to pthread_join */
}

int main(void) {
    pthread_t tid[NUM_THREADS];
    struct task tasks[NUM_THREADS];
    int chunk = 1000 / NUM_THREADS;

    for (int i = 0; i < NUM_THREADS; i++) {
        tasks[i].id = i;
        tasks[i].from = i * chunk + 1;
        tasks[i].to = (i + 1) * chunk;
        if (pthread_create(&tid[i], NULL, worker, &tasks[i]) != 0) {
            fprintf(stderr, "pthread_create failed\n");
            return EXIT_FAILURE;
        }
    }

    long total = 0;
    for (int i = 0; i < NUM_THREADS; i++) {
        void *ret;
        pthread_join(tid[i], &ret); /* wait for thread i to finish */
        total += ((struct task *)ret)->sum;
    }
    printf("Total of 1..1000 = %ld (expected 500500)\n", total);
    return EXIT_SUCCESS;
}
