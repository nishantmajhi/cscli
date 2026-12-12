/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Classical IPC: Readers-Writers
 * First readers-writers solution (readers' preference): many readers may
 * read together; a writer needs exclusive access. Uses a mutex for the
 * reader count and a semaphore "db" for the shared data.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_readers_writers.c -o os_readers_writers
 * Run:   ./os_readers_writers
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <semaphore.h>
#include <stdio.h>
#include <time.h>

#define READERS 4
#define WRITERS 2

static sem_t db;                 /* controls access to the database */
static pthread_mutex_t rc_mutex = PTHREAD_MUTEX_INITIALIZER;
static int read_count = 0;       /* readers currently reading */
static int shared_data = 0;

static void pause_ms(long ms) {
    struct timespec d = {ms / 1000, (ms % 1000) * 1000000L};
    nanosleep(&d, NULL);
}

static void *reader(void *arg) {
    int id = *(int *)arg;
    for (int k = 0; k < 2; k++) {
        pthread_mutex_lock(&rc_mutex);
        if (++read_count == 1)
            sem_wait(&db);       /* first reader locks out writers */
        pthread_mutex_unlock(&rc_mutex);

        printf("Reader %d reads %d (readers inside: %d)\n", id, shared_data, read_count);
        pause_ms(50);

        pthread_mutex_lock(&rc_mutex);
        if (--read_count == 0)
            sem_post(&db);       /* last reader lets writers in */
        pthread_mutex_unlock(&rc_mutex);
        pause_ms(30);
    }
    return NULL;
}

static void *writer(void *arg) {
    int id = *(int *)arg;
    for (int k = 0; k < 2; k++) {
        sem_wait(&db);           /* exclusive access */
        shared_data += 10;
        printf("Writer %d wrote %d\n", id, shared_data);
        pause_ms(60);
        sem_post(&db);
        pause_ms(40);
    }
    return NULL;
}

int main(void) {
    pthread_t r[READERS], w[WRITERS];
    int rid[READERS], wid[WRITERS];
    sem_init(&db, 0, 1);

    for (int i = 0; i < READERS; i++) {
        rid[i] = i + 1;
        pthread_create(&r[i], NULL, reader, &rid[i]);
    }
    for (int i = 0; i < WRITERS; i++) {
        wid[i] = i + 1;
        pthread_create(&w[i], NULL, writer, &wid[i]);
    }
    for (int i = 0; i < READERS; i++)
        pthread_join(r[i], NULL);
    for (int i = 0; i < WRITERS; i++)
        pthread_join(w[i], NULL);

    sem_destroy(&db);
    printf("Final value = %d\n", shared_data);
    return 0;
}
