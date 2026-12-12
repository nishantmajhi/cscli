/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Concurrent TCP server using fork()
 * The parent only accepts connections; each client is handled by its own
 * child process, so many clients are served at the same time. SIGCHLD is
 * handled to reap finished children (no zombies). Service: echo with a
 * line counter.
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_concurrent_server.c -o cn_tcp_concurrent_server
 * Run:   ./cn_tcp_concurrent_server [port]   (default 9000; test with several cn_tcp_echo_client)
 */
#define _POSIX_C_SOURCE 200809L
#include <arpa/inet.h>
#include <errno.h>
#include <netinet/in.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <unistd.h>

static void reap(int sig) {
    (void)sig;
    int saved = errno;
    while (waitpid(-1, NULL, WNOHANG) > 0)
        ;
    errno = saved;
}

int main(int argc, char *argv[]) {
    int port = argc > 1 ? atoi(argv[1]) : 9000;
    struct sigaction sa;
    sa.sa_handler = reap;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_RESTART;          /* restart accept() after the handler */
    sigaction(SIGCHLD, &sa, NULL);

    int lfd = socket(AF_INET, SOCK_STREAM, 0);
    int yes = 1;
    setsockopt(lfd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);
    struct sockaddr_in addr = {0};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = htons((unsigned short)port);
    if (bind(lfd, (struct sockaddr *)&addr, sizeof addr) < 0 || listen(lfd, 10) < 0) {
        perror("bind/listen");
        return 1;
    }
    printf("Concurrent server (PID %d) on port %d\n", (int)getpid(), port);
    fflush(stdout);

    for (;;) {
        struct sockaddr_in cli;
        socklen_t len = sizeof cli;
        int conn = accept(lfd, (struct sockaddr *)&cli, &len);
        if (conn < 0) continue;

        pid_t pid = fork();
        if (pid == 0) {                /* child: serve this client only */
            close(lfd);
            char ip[INET_ADDRSTRLEN];
            inet_ntop(AF_INET, &cli.sin_addr, ip, sizeof ip);
            printf("[child %d] serving %s:%d\n", (int)getpid(), ip, ntohs(cli.sin_port));
            fflush(stdout);
            char buf[1024];
            ssize_t n;
            while ((n = recv(conn, buf, sizeof buf, 0)) > 0)
                send(conn, buf, (size_t)n, 0);
            printf("[child %d] client done\n", (int)getpid());
            fflush(stdout);
            close(conn);
            _exit(0);
        }
        close(conn);                   /* parent does not use this socket */
    }
}
