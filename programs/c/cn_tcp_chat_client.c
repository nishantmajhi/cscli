/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Socket programming: TCP chat (client side)
 * Connects to cn_tcp_chat_server; poll() multiplexes keyboard input and
 * incoming messages. Type "bye" to end the chat.
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_chat_client.c -o cn_tcp_chat_client
 * Run:   ./cn_tcp_chat_client [server-ip] [port]   (default 127.0.0.1 9002)
 */
#define _POSIX_C_SOURCE 200809L
#include <arpa/inet.h>
#include <netinet/in.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    const char *ip = argc > 1 ? argv[1] : "127.0.0.1";
    int port = argc > 2 ? atoi(argv[2]) : 9002;

    int fd = socket(AF_INET, SOCK_STREAM, 0);
    struct sockaddr_in srv = {0};
    srv.sin_family = AF_INET;
    srv.sin_port = htons((unsigned short)port);
    inet_pton(AF_INET, ip, &srv.sin_addr);
    if (connect(fd, (struct sockaddr *)&srv, sizeof srv) < 0) { perror("connect"); return 1; }
    printf("Connected to chat server %s:%d (\"bye\" to quit).\n", ip, port);
    fflush(stdout);

    struct pollfd fds[2] = {{STDIN_FILENO, POLLIN, 0}, {fd, POLLIN, 0}};
    char buf[512];
    int stdin_open = 1;
    for (;;) {
        fds[0].fd = stdin_open ? STDIN_FILENO : -1;
        if (poll(fds, 2, -1) < 0) { perror("poll"); break; }

        if (fds[1].revents & (POLLIN | POLLHUP)) {
            ssize_t n = recv(fd, buf, sizeof buf - 1, 0);
            if (n <= 0) { printf("Server closed the chat.\n"); break; }
            buf[n] = '\0';
            printf("Server: %s", buf);
            fflush(stdout);
            if (strncmp(buf, "bye", 3) == 0) break;
        }
        if (fds[0].revents & (POLLIN | POLLHUP)) {
            if (!fgets(buf, sizeof buf, stdin)) { stdin_open = 0; continue; }
            send(fd, buf, strlen(buf), 0);
            if (strncmp(buf, "bye", 3) == 0) break;
        }
    }
    close(fd);
    printf("Chat ended.\n");
    return 0;
}
