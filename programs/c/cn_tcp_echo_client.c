/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Socket programming: TCP echo client
 * Connects to the echo server, sends each line typed on stdin and prints
 * the server's reply. socket() -> connect() -> send()/recv() -> close().
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_echo_client.c -o cn_tcp_echo_client
 * Run:   ./cn_tcp_echo_client [server-ip] [port]   (default 127.0.0.1 9000)
 *        e.g.  printf 'hello\nworld\n' | ./cn_tcp_echo_client
 */
#define _POSIX_C_SOURCE 200809L
#include <arpa/inet.h>
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    const char *ip = argc > 1 ? argv[1] : "127.0.0.1";
    int port = argc > 2 ? atoi(argv[2]) : 9000;

    int fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) { perror("socket"); return 1; }

    struct sockaddr_in server;
    memset(&server, 0, sizeof server);
    server.sin_family = AF_INET;
    server.sin_port = htons((unsigned short)port);
    if (inet_pton(AF_INET, ip, &server.sin_addr) != 1) {
        fprintf(stderr, "Invalid IPv4 address: %s\n", ip);
        return 1;
    }
    if (connect(fd, (struct sockaddr *)&server, sizeof server) < 0) {  /* 3-way handshake */
        perror("connect");
        return 1;
    }
    printf("Connected to %s:%d. Type lines (Ctrl+D to quit).\n", ip, port);

    char line[1024], reply[1024];
    while (fgets(line, sizeof line, stdin)) {
        size_t len = strlen(line);
        if (send(fd, line, len, 0) < 0) { perror("send"); break; }
        /* TCP is a byte stream: read until we have all bytes we sent */
        size_t got = 0;
        while (got < len) {
            ssize_t n = recv(fd, reply + got, sizeof reply - 1 - got, 0);
            if (n <= 0) { printf("Server closed connection\n"); close(fd); return 0; }
            got += (size_t)n;
        }
        reply[got] = '\0';
        printf("Echo from server: %s", reply);
    }
    close(fd);   /* sends FIN */
    return 0;
}
