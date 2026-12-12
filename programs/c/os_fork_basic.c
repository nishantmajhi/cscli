/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Process creation with fork()
 * fork() duplicates the calling process; it returns 0 in the child and the
 * child's PID in the parent. Each process prints its own PID and PPID.
 * Build: gcc -Wall -Wextra -std=c11 os_fork_basic.c -o os_fork_basic
 * Run:   ./os_fork_basic
 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void) {
    int x = 10; /* each process gets its own copy of this variable */

    printf("Before fork: PID = %d\n", (int)getpid());
    fflush(stdout); /* flush so the buffer is not duplicated into the child */

    pid_t pid = fork();
    if (pid < 0) {
        perror("fork");
        return EXIT_FAILURE;
    }

    if (pid == 0) {
        /* child process */
        x += 5;
        printf("Child : PID = %d, PPID = %d, x = %d\n",
               (int)getpid(), (int)getppid(), x);
    } else {
        /* parent process: wait so the child finishes first */
        wait(NULL);
        x -= 5;
        printf("Parent: PID = %d, child PID = %d, x = %d\n",
               (int)getpid(), (int)pid, x);
    }
    return EXIT_SUCCESS;
}
