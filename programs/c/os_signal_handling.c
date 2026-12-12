/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - Signals
 * Installs handlers with sigaction() for SIGUSR1 and SIGINT. The parent
 * sends SIGUSR1 to a child with kill(); the child counts the signals. Also
 * shows alarm() delivering SIGALRM. Press Ctrl+C during the wait to see
 * SIGINT being caught.
 * Build: gcc -Wall -Wextra -std=c11 os_signal_handling.c -o os_signal_handling
 * Run:   ./os_signal_handling
 */
#define _POSIX_C_SOURCE 200809L
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

static volatile sig_atomic_t usr1_count = 0;
static volatile sig_atomic_t got_alarm = 0;
static volatile sig_atomic_t got_int = 0;

/* handlers should only do async-signal-safe work: set a flag */
static void on_usr1(int sig) { (void)sig; usr1_count++; }
static void on_alarm(int sig) { (void)sig; got_alarm = 1; }
static void on_int(int sig) { (void)sig; got_int = 1; }

static void install(int sig, void (*handler)(int)) {
    struct sigaction sa;
    sa.sa_handler = handler;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = 0;
    sigaction(sig, &sa, NULL);
}

int main(void) {
    install(SIGUSR1, on_usr1);
    install(SIGALRM, on_alarm);
    install(SIGINT, on_int);

    /* block SIGUSR1 so it cannot arrive between testing the counter and
     * going to sleep; sigsuspend() unblocks it atomically while sleeping */
    sigset_t block, old;
    sigemptyset(&block);
    sigaddset(&block, SIGUSR1);
    sigprocmask(SIG_BLOCK, &block, &old);

    pid_t pid = fork();
    if (pid == 0) {
        /* child: wait for signals until it has seen three SIGUSR1 */
        while (usr1_count < 3)
            sigsuspend(&old);           /* sleep until a signal arrives */
        printf("Child: received SIGUSR1 %d times, exiting\n", (int)usr1_count);
        fflush(stdout); /* _exit() does not flush stdio buffers */
        _exit(0);
    }

    for (int i = 1; i <= 3; i++) {
        sleep(1);
        printf("Parent: sending SIGUSR1 #%d to child %d\n", i, (int)pid);
        fflush(stdout);
        kill(pid, SIGUSR1);
    }
    waitpid(pid, NULL, 0);

    printf("Parent: alarm(2) set, waiting...\n");
    fflush(stdout);
    alarm(2);
    while (!got_alarm && !got_int)
        pause();
    if (got_alarm)
        printf("Parent: caught SIGALRM\n");
    if (got_int)
        printf("Parent: caught SIGINT (Ctrl+C) instead of terminating\n");
    return EXIT_SUCCESS;
}
