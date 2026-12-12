/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Single-process multi-client server with select()
 * I/O multiplexing: select() reports which sockets are readable, so one
 * process can serve the listening socket and many clients. Every message
 * from a client is broadcast to all other clients (a tiny chat room).
 * Build: gcc -Wall -Wextra -std=c11 cn_select_multiclient_server.c -o cn_select_multiclient_server
 * Run:   ./cn_select_multiclient_server [port]   (default 9004; connect with cn_tcp_chat_client 127.0.0.1 9004)
 */
#define _DEFAULT_SOURCE
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    int port = argc > 1 ? atoi(argv[1]) : 9004;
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
    printf("select() chat room on port %d\n", port);
    fflush(stdout);

    fd_set all;                  /* every socket we watch */
    FD_ZERO(&all);
    FD_SET(lfd, &all);
    int maxfd = lfd;

    for (;;) {
        fd_set ready = all;      /* select() modifies its argument */
        if (select(maxfd + 1, &ready, NULL, NULL, NULL) < 0) { perror("select"); return 1; }

        for (int fd = 0; fd <= maxfd; fd++) {
            if (!FD_ISSET(fd, &ready)) continue;
            if (fd == lfd) {     /* new connection */
                int c = accept(lfd, NULL, NULL);
                if (c < 0 || c >= FD_SETSIZE) { if (c >= 0) close(c); continue; }
                FD_SET(c, &all);
                if (c > maxfd) maxfd = c;
                printf("Client on socket %d joined\n", c);
                const char *hello = "Welcome to the chat room\n";
                send(c, hello, strlen(hello), 0);
            } else {             /* data from a client */
                char buf[512], msg[600];
                ssize_t n = recv(fd, buf, sizeof buf - 1, 0);
                if (n <= 0) {
                    printf("Client on socket %d left\n", fd);
                    close(fd);
                    FD_CLR(fd, &all);
                    continue;
                }
                buf[n] = '\0';
                int m = snprintf(msg, sizeof msg, "[user%d] %s", fd, buf);
                printf("%s", msg);
                for (int other = 0; other <= maxfd; other++)
                    if (FD_ISSET(other, &all) && other != lfd && other != fd)
                        send(other, msg, (size_t)m, 0);
            }
            fflush(stdout);
        }
    }
}
