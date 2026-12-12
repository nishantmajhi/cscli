/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Classical IPC: Sleeping Barber
 * One barber, one barber chair and CHAIRS waiting chairs. Customers who find
 * all chairs full leave. Semaphores: customers (waiting customers), barber
 * (barber ready) and a mutex for the "waiting" counter.
 * Build: gcc -Wall -Wextra -std=c11 -pthread os_sleeping_barber.c -o os_sleeping_barber
 * Run:   ./os_sleeping_barber
 */
#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <semaphore.h>
#include <stdio.h>
#include <time.h>

#define CHAIRS 3
#define CUSTOMERS 8

static sem_t customers;   /* number of customers waiting for service */
static sem_t barber;      /* barber ready to cut hair */
static pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;
static int waiting = 0;   /* customers sitting in waiting chairs */
static int served = 0, left = 0;

static void pause_ms(long ms) {
    struct timespec d = {0, ms * 1000000L};
    nanosleep(&d, NULL);
}

static void *barber_thread(void *arg) {
    (void)arg;
    for (;;) {
        sem_wait(&customers);        /* sleep if no customers */
        pthread_mutex_lock(&mutex);
        if (waiting == 0 && served + left == CUSTOMERS) { /* shop closed */
            pthread_mutex_unlock(&mutex);
            break;
        }
        waiting--;
        pthread_mutex_unlock(&mutex);
        sem_post(&barber);           /* call next customer to the chair */
        printf("Barber: cutting hair\n");
        pause_ms(100);
    }
    printf("Barber: shop closed, going home\n");
    return NULL;
}

static void *customer_thread(void *arg) {
    int id = *(int *)arg;
    pthread_mutex_lock(&mutex);
    if (waiting < CHAIRS) {
        waiting++;
        printf("Customer %d sits down (waiting: %d)\n", id, waiting);
        sem_post(&customers);        /* wake the barber if necessary */
        pthread_mutex_unlock(&mutex);
        sem_wait(&barber);           /* wait until the barber is free */
        printf("Customer %d is getting a haircut\n", id);
        pthread_mutex_lock(&mutex);
        served++;
        pthread_mutex_unlock(&mutex);
    } else {
        left++;
        printf("Customer %d finds no free chair and leaves\n", id);
        pthread_mutex_unlock(&mutex);
    }
    return NULL;
}

int main(void) {
    pthread_t b, c[CUSTOMERS];
    int id[CUSTOMERS];
    sem_init(&customers, 0, 0);
    sem_init(&barber, 0, 0);

    pthread_create(&b, NULL, barber_thread, NULL);
    for (int i = 0; i < CUSTOMERS; i++) {
        id[i] = i + 1;
        pthread_create(&c[i], NULL, customer_thread, &id[i]);
        pause_ms(40);                /* customers arrive every 40 ms */
    }
    for (int i = 0; i < CUSTOMERS; i++)
        pthread_join(c[i], NULL);

    sem_post(&customers);            /* wake the barber so it can close */
    pthread_join(b, NULL);
    printf("Served: %d, Left without haircut: %d\n", served, left);
    return 0;
}
