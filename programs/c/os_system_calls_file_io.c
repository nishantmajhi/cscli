/* Course: CSC264 Operating Systems
 * Unit 1: Operating System Overview - System calls
 * Uses the low-level system calls open(), write(), lseek(), read() and
 * close() directly (no stdio buffering) to create and read back a file.
 * Build: gcc -Wall -Wextra -std=c11 os_system_calls_file_io.c -o os_system_calls_file_io
 * Run:   ./os_system_calls_file_io   (creates and deletes syscall_demo.txt)
 */
#define _POSIX_C_SOURCE 200809L
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

int main(void) {
    const char *path = "syscall_demo.txt";
    const char *msg = "Hello from the write() system call!\n";

    /* open() returns a small integer: the file descriptor */
    int fd = open(path, O_CREAT | O_RDWR | O_TRUNC, 0644);
    if (fd < 0) {
        perror("open");
        return EXIT_FAILURE;
    }
    printf("open()  -> file descriptor %d\n", fd);

    ssize_t n = write(fd, msg, strlen(msg));
    printf("write() -> %zd bytes written\n", n);

    off_t pos = lseek(fd, 0, SEEK_SET); /* rewind to the start */
    printf("lseek() -> offset %ld\n", (long)pos);

    char buf[128];
    n = read(fd, buf, sizeof buf - 1);
    if (n < 0) {
        perror("read");
        close(fd);
        return EXIT_FAILURE;
    }
    buf[n] = '\0';
    printf("read()  -> %zd bytes: %s", n, buf);

    struct stat st;
    if (fstat(fd, &st) == 0)
        printf("fstat() -> size %ld bytes, mode %o\n",
               (long)st.st_size, (unsigned)(st.st_mode & 0777));

    close(fd);
    unlink(path); /* delete the file (also a system call) */
    printf("close() and unlink() done\n");
    return EXIT_SUCCESS;
}
