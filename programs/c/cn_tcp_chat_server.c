/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Socket programming: TCP chat (server side)
 * Accepts one client and lets both sides type messages at any time.
 * poll() waits on stdin and the socket together, so neither side blocks
 * the other. Type "bye" to end the chat.
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_chat_server.c -o cn_tcp_chat_server
 * Run:   ./cn_tcp_chat_server [port]   (default 9002; pair: cn_tcp_chat_client)
 */
#define _POSIX_C_SOURCE 200809L
#include <netinet/in.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    int port = argc > 1 ? atoi(argv[1]) : 9002;
    int lfd = socket(AF_INET, SOCK_STREAM, 0);
    int yes = 1;
    setsockopt(lfd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);

    struct sockaddr_in addr = {0};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = htons((unsigned short)port);
    if (bind(lfd, (struct sockaddr *)&addr, sizeof addr) < 0 || listen(lfd, 1) < 0) {
        perror("bind/listen");
        return 1;
    }
    printf("Chat server waiting on port %d...\n", port);
    fflush(stdout);
    int conn = accept(lfd, NULL, NULL);
    if (conn < 0) { perror("accept"); return 1; }
    close(lfd);
    printf("Client connected. Start chatting (\"bye\" to quit).\n");
    fflush(stdout);

    struct pollfd fds[2] = {{STDIN_FILENO, POLLIN, 0}, {conn, POLLIN, 0}};
    char buf[512];
    int stdin_open = 1;
    for (;;) {
        fds[0].fd = stdin_open ? STDIN_FILENO : -1;  /* negative fd = ignored */
        if (poll(fds, 2, -1) < 0) { perror("poll"); break; }

        if (fds[1].revents & (POLLIN | POLLHUP)) {   /* message from client */
            ssize_t n = recv(conn, buf, sizeof buf - 1, 0);
            if (n <= 0) { printf("Client left the chat.\n"); break; }
            buf[n] = '\0';
            printf("Client: %s", buf);
            fflush(stdout);
            if (strncmp(buf, "bye", 3) == 0) break;
        }
        if (fds[0].revents & (POLLIN | POLLHUP)) {   /* we typed something */
            if (!fgets(buf, sizeof buf, stdin)) { stdin_open = 0; continue; }
            send(conn, buf, strlen(buf), 0);
            if (strncmp(buf, "bye", 3) == 0) break;
        }
    }
    close(conn);
    printf("Chat ended.\n");
    return 0;
}
