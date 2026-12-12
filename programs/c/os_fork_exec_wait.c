/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - fork(), exec() and wait()
 * The parent forks a child, the child replaces itself with the "ls -l"
 * program using execvp(), and the parent waits and reports the exit status.
 * Build: gcc -Wall -Wextra -std=c11 os_fork_exec_wait.c -o os_fork_exec_wait
 * Run:   ./os_fork_exec_wait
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
        /* child: argv list for the new program, terminated by NULL */
        char *args[] = {"ls", "-l", "/", NULL};
        printf("Child %d: executing 'ls -l /'\n", (int)getpid());
        fflush(stdout);
        execvp(args[0], args);
        /* exec only returns on error */
        perror("execvp");
        _exit(127);
    }

    int status;
    pid_t done = waitpid(pid, &status, 0); /* block until the child ends */
    if (done < 0) {
        perror("waitpid");
        return EXIT_FAILURE;
    }
    if (WIFEXITED(status))
        printf("Parent: child %d exited with status %d\n",
               (int)done, WEXITSTATUS(status));
    else if (WIFSIGNALED(status))
        printf("Parent: child %d killed by signal %d\n",
               (int)done, WTERMSIG(status));
    return EXIT_SUCCESS;
}
