/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - IPC with a named pipe (FIFO)
 * mkfifo() creates a special file in the file system. Unlike an unnamed
 * pipe, unrelated processes can open it by name. Here a writer and a reader
 * process (created with fork for convenience) talk through /tmp/os_demo_fifo.
 * Build: gcc -Wall -Wextra -std=c11 os_named_pipe_fifo.c -o os_named_pipe_fifo
 * Run:   ./os_named_pipe_fifo   (also try: mkfifo f; cat f & echo hi > f)
 */
#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

#define FIFO_PATH "/tmp/os_demo_fifo"

int main(void) {
    if (mkfifo(FIFO_PATH, 0666) == -1 && errno != EEXIST) {
        perror("mkfifo");
        return EXIT_FAILURE;
    }
    printf("Created FIFO %s\n", FIFO_PATH);

    fflush(stdout); /* flush first so buffered output is not copied into the child */
    pid_t pid = fork();
    if (pid < 0) {
        perror("fork");
        return EXIT_FAILURE;
    }

    if (pid == 0) {
        /* reader: open() blocks until a writer opens the other end */
        int fd = open(FIFO_PATH, O_RDONLY);
        if (fd < 0) {
            perror("open reader");
            _exit(1);
        }
        char buf[128];
        ssize_t n;
        while ((n = read(fd, buf, sizeof buf - 1)) > 0) {
            buf[n] = '\0';
            printf("Reader got: %s", buf);
        }
        close(fd);
        fflush(stdout); /* _exit() does not flush stdio buffers */
        _exit(0);
    }

    /* writer */
    int fd = open(FIFO_PATH, O_WRONLY);
    if (fd < 0) {
        perror("open writer");
        return EXIT_FAILURE;
    }
    const char *lines[] = {"message 1 through the FIFO\n",
                           "message 2 through the FIFO\n"};
    for (int i = 0; i < 2; i++) {
        printf("Writer sends: %s", lines[i]);
        fflush(stdout);
        if (write(fd, lines[i], strlen(lines[i])) < 0)
            perror("write");
        sleep(1);
    }
    close(fd);
    wait(NULL);
    unlink(FIFO_PATH); /* remove the FIFO special file */
    printf("FIFO removed\n");
    return EXIT_SUCCESS;
}
