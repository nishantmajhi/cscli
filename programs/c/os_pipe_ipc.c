/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - IPC with an (unnamed) pipe
 * pipe() gives two descriptors: fd[0] for reading, fd[1] for writing. The
 * parent writes messages, the child reads them, converts them to upper case
 * and prints them. Unused ends are closed so EOF is detected.
 * Build: gcc -Wall -Wextra -std=c11 os_pipe_ipc.c -o os_pipe_ipc
 * Run:   ./os_pipe_ipc
 */
#define _POSIX_C_SOURCE 200809L
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

int main(void) {
    int fd[2];
    if (pipe(fd) == -1) {
        perror("pipe");
        return EXIT_FAILURE;
    }

    pid_t pid = fork();
    if (pid < 0) {
        perror("fork");
        return EXIT_FAILURE;
    }

    if (pid == 0) {              /* child: reader */
        close(fd[1]);            /* close unused write end */
        char buf[64];
        ssize_t n;
        while ((n = read(fd[0], buf, sizeof buf)) > 0) {
            for (ssize_t i = 0; i < n; i++)
                buf[i] = (char)toupper((unsigned char)buf[i]);
            printf("Child received: %.*s", (int)n, buf);
            fflush(stdout);
        }
        close(fd[0]);
        printf("Child: EOF on pipe, exiting\n");
        fflush(stdout); /* _exit() does not flush stdio buffers */
        _exit(0);
    }

    /* parent: writer */
    close(fd[0]);                /* close unused read end */
    const char *msgs[] = {"hello child\n", "pipes are one-way\n", "bye\n"};
    for (int i = 0; i < 3; i++) {
        printf("Parent sending: %s", msgs[i]);
        fflush(stdout);
        if (write(fd[1], msgs[i], strlen(msgs[i])) < 0)
            perror("write");
        sleep(1);
    }
    close(fd[1]);                /* child's read() now returns 0 (EOF) */
    wait(NULL);
    return EXIT_SUCCESS;
}
