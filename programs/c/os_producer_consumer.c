/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Classical IPC: Producer-Consumer
 * Bounded buffer solved with two counting semaphores (empty, full) and a
 * mutex, as in Tanenbaum. One producer and one consumer thread.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_producer_consumer.c -o os_producer_consumer
 * Run:   ./os_producer_consumer
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <semaphore.h>
#include <stdio.h>

#define BUFFER_SIZE 5
#define ITEMS 12

static int buffer[BUFFER_SIZE];
static int in = 0, out = 0;   /* next slot to fill / to empty */

static sem_t empty;           /* counts empty slots (starts at BUFFER_SIZE) */
static sem_t full;            /* counts full slots  (starts at 0) */
static pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;

static void *producer(void *arg) {
    (void)arg;
    for (int item = 1; item <= ITEMS; item++) {
        sem_wait(&empty);             /* wait for a free slot */
        pthread_mutex_lock(&mutex);
        buffer[in] = item;
        printf("Produced %2d into slot %d\n", item, in);
        in = (in + 1) % BUFFER_SIZE;
        pthread_mutex_unlock(&mutex);
        sem_post(&full);              /* one more item available */
    }
    return NULL;
}

static void *consumer(void *arg) {
    (void)arg;
    for (int i = 0; i < ITEMS; i++) {
        sem_wait(&full);              /* wait for an item */
        pthread_mutex_lock(&mutex);
        int item = buffer[out];
        printf("            Consumed %2d from slot %d\n", item, out);
        out = (out + 1) % BUFFER_SIZE;
        pthread_mutex_unlock(&mutex);
        sem_post(&empty);             /* one more free slot */
    }
    return NULL;
}

int main(void) {
    pthread_t p, c;
    sem_init(&empty, 0, BUFFER_SIZE);
    sem_init(&full, 0, 0);

    pthread_create(&p, NULL, producer, NULL);
    pthread_create(&c, NULL, consumer, NULL);
    pthread_join(p, NULL);
    pthread_join(c, NULL);

    sem_destroy(&empty);
    sem_destroy(&full);
    printf("All %d items produced and consumed.\n", ITEMS);
    return 0;
}
