/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - IPC with shared memory (System V)
 * shmget() creates a segment, shmat() maps it into the address space. The
 * child writes into it and the parent reads the same physical memory.
 * Build: gcc -Wall -Wextra -std=c11 os_shared_memory.c -o os_shared_memory
 * Run:   ./os_shared_memory
 */
#define _DEFAULT_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ipc.h>
#include <sys/shm.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

struct shared {
    int count;
    int squares[10];
    char note[64];
};

int main(void) {
    int shmid = shmget(IPC_PRIVATE, sizeof(struct shared), IPC_CREAT | 0600);
    if (shmid == -1) {
        perror("shmget");
        return EXIT_FAILURE;
    }
    struct shared *mem = shmat(shmid, NULL, 0); /* attach before fork */
    if (mem == (void *)-1) {
        perror("shmat");
        return EXIT_FAILURE;
    }
    printf("Shared memory id %d attached at %p\n", shmid, (void *)mem);

    fflush(stdout); /* flush first so buffered output is not copied into the child */
    pid_t pid = fork();
    if (pid == 0) {                  /* child: writer */
        mem->count = 10;
        for (int i = 0; i < 10; i++)
            mem->squares[i] = (i + 1) * (i + 1);
        snprintf(mem->note, sizeof mem->note, "written by child %d", (int)getpid());
        shmdt(mem);
        _exit(0);
    }

    wait(NULL);                      /* wait() is our simple synchronization */
    printf("Parent reads: %s\nSquares:", mem->note);
    for (int i = 0; i < mem->count; i++)
        printf(" %d", mem->squares[i]);
    printf("\n");

    shmdt(mem);                      /* detach */
    shmctl(shmid, IPC_RMID, NULL);   /* mark segment for deletion */
    return EXIT_SUCCESS;
}
