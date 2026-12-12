/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Monitors (mutex + condition variables)
 * A bounded buffer written as a "monitor": all access goes through
 * functions that hold one lock, and threads wait on condition variables
 * not_full / not_empty. Two producers, two consumers.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_monitor_condition_variable.c -o os_monitor_condition_variable
 * Run:   ./os_monitor_condition_variable
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdio.h>

#define CAPACITY 4
#define PER_PRODUCER 6

/* ---- monitor BoundedBuffer ---- */
static int buf[CAPACITY];
static int count = 0, head = 0, tail = 0;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t not_full = PTHREAD_COND_INITIALIZER;
static pthread_cond_t not_empty = PTHREAD_COND_INITIALIZER;

static void monitor_insert(int item) {
    pthread_mutex_lock(&lock);
    while (count == CAPACITY)            /* "while", not "if": re-check after waking */
        pthread_cond_wait(&not_full, &lock);
    buf[tail] = item;
    tail = (tail + 1) % CAPACITY;
    count++;
    pthread_cond_signal(&not_empty);
    pthread_mutex_unlock(&lock);
}

static int monitor_remove(void) {
    pthread_mutex_lock(&lock);
    while (count == 0)
        pthread_cond_wait(&not_empty, &lock);
    int item = buf[head];
    head = (head + 1) % CAPACITY;
    count--;
    pthread_cond_signal(&not_full);
    pthread_mutex_unlock(&lock);
    return item;
}
/* ---- end of monitor ---- */

static void *producer(void *arg) {
    int id = *(int *)arg;
    for (int i = 0; i < PER_PRODUCER; i++) {
        int item = id * 100 + i;
        monitor_insert(item);
        printf("Producer %d inserted %d\n", id, item);
    }
    return NULL;
}

static void *consumer(void *arg) {
    int id = *(int *)arg;
    for (int i = 0; i < PER_PRODUCER; i++)
        printf("    Consumer %d removed %d\n", id, monitor_remove());
    return NULL;
}

int main(void) {
    pthread_t p[2], c[2];
    int id[2] = {1, 2};
    for (int i = 0; i < 2; i++) {
        pthread_create(&p[i], NULL, producer, &id[i]);
        pthread_create(&c[i], NULL, consumer, &id[i]);
    }
    for (int i = 0; i < 2; i++) {
        pthread_join(p[i], NULL);
        pthread_join(c[i], NULL);
    }
    printf("Done. Items left in buffer: %d\n", count);
    return 0;
}
