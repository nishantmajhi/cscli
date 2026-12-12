/* Course: CSC264 Operating Systems
 * Unit 1: Operating System Overview - The Shell
 * A tiny command interpreter: read a line, split it into words, fork a child
 * that execvp()s the command, and wait for it. Supports the built-ins
 * "cd" and "exit".
 * Build: gcc -Wall -Wextra -std=c11 os_mini_shell.c -o os_mini_shell
 * Run:   ./os_mini_shell   (or: printf 'ls\npwd\nexit\n' | ./os_mini_shell)
 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

#define MAX_ARGS 32

int main(void) {
    char line[512];

    for (;;) {
        printf("mysh> ");
        fflush(stdout);
        if (fgets(line, sizeof line, stdin) == NULL) {
            printf("\n");
            break; /* end of input */
        }

        /* tokenize the line into argv[] */
        char *argv[MAX_ARGS];
        int argc = 0;
        for (char *tok = strtok(line, " \t\n"); tok && argc < MAX_ARGS - 1;
             tok = strtok(NULL, " \t\n"))
            argv[argc++] = tok;
        argv[argc] = NULL;
        if (argc == 0)
            continue;

        /* built-in commands run inside the shell process itself */
        if (strcmp(argv[0], "exit") == 0)
            break;
        if (strcmp(argv[0], "cd") == 0) {
            const char *dir = argc > 1 ? argv[1] : getenv("HOME");
            if (dir == NULL || chdir(dir) != 0)
                perror("cd");
            continue;
        }

        /* external command: fork + exec + wait */
        fflush(stdout); /* flush first so buffered output is not copied into the child */
        pid_t pid = fork();
        if (pid < 0) {
            perror("fork");
            continue;
        }
        if (pid == 0) {
            execvp(argv[0], argv);
            fprintf(stderr, "mysh: %s: command not found\n", argv[0]);
            _exit(127);
        }
        int status;
        waitpid(pid, &status, 0);
        if (WIFEXITED(status) && WEXITSTATUS(status) != 0)
            printf("[exit status %d]\n", WEXITSTATUS(status));
    }
    printf("Bye.\n");
    return 0;
}
