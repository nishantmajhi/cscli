/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Socket programming: TCP echo server
 * Iterative TCP server: socket() -> bind() -> listen() -> accept(), then
 * echo every byte back to the client until it disconnects.
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_echo_server.c -o cn_tcp_echo_server
 * Run:   ./cn_tcp_echo_server [port]   (default 9000; pair: cn_tcp_echo_client)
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
    int port = argc > 1 ? atoi(argv[1]) : 9000;

    int listen_fd = socket(AF_INET, SOCK_STREAM, 0);   /* TCP socket */
    if (listen_fd < 0) { perror("socket"); return 1; }

    int yes = 1;  /* allow quick restart without "Address already in use" */
    setsockopt(listen_fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);

    struct sockaddr_in addr;
    memset(&addr, 0, sizeof addr);
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);   /* all local interfaces */
    addr.sin_port = htons((unsigned short)port); /* host to network byte order */

    if (bind(listen_fd, (struct sockaddr *)&addr, sizeof addr) < 0) { perror("bind"); return 1; }
    if (listen(listen_fd, 5) < 0) { perror("listen"); return 1; }
    printf("TCP echo server listening on port %d\n", port);
    fflush(stdout);

    for (;;) {
        struct sockaddr_in client;
        socklen_t len = sizeof client;
        int conn = accept(listen_fd, (struct sockaddr *)&client, &len); /* blocks */
        if (conn < 0) { perror("accept"); continue; }

        char ip[INET_ADDRSTRLEN];
        inet_ntop(AF_INET, &client.sin_addr, ip, sizeof ip);
        printf("Client connected: %s:%d\n", ip, ntohs(client.sin_port));
        fflush(stdout);

        char buf[1024];
        ssize_t n;
        while ((n = recv(conn, buf, sizeof buf, 0)) > 0) {
            printf("Received %zd bytes: %.*s", n, (int)n, buf);
            if (buf[n - 1] != '\n') printf("\n");
            fflush(stdout);
            send(conn, buf, (size_t)n, 0);        /* echo back */
        }
        printf("Client %s:%d disconnected\n", ip, ntohs(client.sin_port));
        fflush(stdout);
        close(conn);
    }
}
