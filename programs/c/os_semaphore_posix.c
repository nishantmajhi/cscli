/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Counting semaphore
 * A POSIX semaphore initialised to 2 lets at most two of five threads use a
 * "resource" (e.g. two printers) at the same time. sem_wait = P/down,
 * sem_post = V/up.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_semaphore_posix.c -o os_semaphore_posix
 * Run:   ./os_semaphore_posix
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <semaphore.h>
#include <stdio.h>
#include <time.h>

#define THREADS 5

static sem_t printers;          /* counting semaphore */
static pthread_mutex_t out = PTHREAD_MUTEX_INITIALIZER;
static int in_use = 0;          /* how many threads are inside right now */

static void *job(void *arg) {
    int id = *(int *)arg;
    sem_wait(&printers); /* P(): blocks if the count is 0 */

    pthread_mutex_lock(&out);
    in_use++;
    printf("Job %d got a printer   (in use: %d)\n", id, in_use);
    pthread_mutex_unlock(&out);

    struct timespec d = {0, 200 * 1000000L}; /* "print" for 200 ms */
    nanosleep(&d, NULL);

    pthread_mutex_lock(&out);
    in_use--;
    printf("Job %d released printer (in use: %d)\n", id, in_use);
    pthread_mutex_unlock(&out);

    sem_post(&printers); /* V(): wake a waiting job */
    return NULL;
}

int main(void) {
    pthread_t t[THREADS];
    int id[THREADS];
    sem_init(&printers, 0, 2); /* 0 = shared between threads, initial value 2 */

    for (int i = 0; i < THREADS; i++) {
        id[i] = i + 1;
        pthread_create(&t[i], NULL, job, &id[i]);
    }
    for (int i = 0; i < THREADS; i++)
        pthread_join(t[i], NULL);

    sem_destroy(&printers);
    printf("Never more than 2 jobs held a printer at once.\n");
    return 0;
}
