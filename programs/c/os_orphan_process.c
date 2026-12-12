/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Orphan process
 * The parent exits while the child is still running. The orphaned child is
 * adopted by init/systemd (or a subreaper), so its PPID changes.
 * Build: gcc -Wall -Wextra -std=c11 os_orphan_process.c -o os_orphan_process
 * Run:   ./os_orphan_process   (child output appears after the prompt returns)
 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <unistd.h>

int main(void) {
    pid_t pid = fork();
    if (pid < 0) {
        perror("fork");
        return EXIT_FAILURE;
    }
    if (pid == 0) {
        printf("Child %d: my parent is %d\n", (int)getpid(), (int)getppid());
        fflush(stdout);
        sleep(2); /* parent exits during this sleep */
        printf("Child %d: now orphaned, adopted by PID %d\n",
               (int)getpid(), (int)getppid());
        return EXIT_SUCCESS;
    }
    printf("Parent %d: exiting without waiting for child %d\n",
           (int)getpid(), (int)pid);
    return EXIT_SUCCESS;
}
