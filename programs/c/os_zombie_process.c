/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Zombie process
 * The child exits immediately but the parent does not call wait() for a few
 * seconds, so the child stays in state Z (zombie) in the process table.
 * Build: gcc -Wall -Wextra -std=c11 os_zombie_process.c -o os_zombie_process
 * Run:   ./os_zombie_process   (the program shows "ps" output itself)
 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void) {
    pid_t pid = fork();
    if (pid < 0) {
        perror("fork");
        return EXIT_FAILURE;
    }
    if (pid == 0) {
        printf("Child %d: exiting now\n", (int)getpid());
        exit(0); /* child terminates; its exit status waits for the parent */
    }

    sleep(1); /* give the child time to exit */
    printf("Parent %d: child %d has exited but was not reaped yet\n",
           (int)getpid(), (int)pid);

    /* show the child's state: STAT column should be Z (defunct) */
    char cmd[64];
    snprintf(cmd, sizeof cmd, "ps -o pid,ppid,stat,cmd -p %d", (int)pid);
    fflush(stdout);
    if (system(cmd) != 0)
        printf("(could not run ps)\n");

    sleep(2);
    wait(NULL); /* reaping removes the zombie entry */
    printf("Parent: child reaped with wait(); zombie is gone\n");
    return EXIT_SUCCESS;
}
