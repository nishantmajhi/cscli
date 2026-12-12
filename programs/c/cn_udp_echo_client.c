/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Socket programming: UDP echo client
 * Sends each stdin line as one datagram with sendto() and waits up to 2
 * seconds for the reply (UDP gives no delivery guarantee, so a timeout is
 * needed).
 * Build: gcc -Wall -Wextra -std=c11 cn_udp_echo_client.c -o cn_udp_echo_client
 * Run:   ./cn_udp_echo_client [server-ip] [port]   (default 127.0.0.1 9001)
 */
#define _POSIX_C_SOURCE 200809L
#include <arpa/inet.h>
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    const char *ip = argc > 1 ? argv[1] : "127.0.0.1";
    int port = argc > 2 ? atoi(argv[2]) : 9001;

    int fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (fd < 0) { perror("socket"); return 1; }

    struct timeval tv = {2, 0};                       /* receive timeout */
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof tv);

    struct sockaddr_in server;
    memset(&server, 0, sizeof server);
    server.sin_family = AF_INET;
    server.sin_port = htons((unsigned short)port);
    if (inet_pton(AF_INET, ip, &server.sin_addr) != 1) {
        fprintf(stderr, "Invalid address\n");
        return 1;
    }

    printf("Sending to %s:%d. Type lines (Ctrl+D to quit).\n", ip, port);
    char line[1024], reply[1500];
    while (fgets(line, sizeof line, stdin)) {
        line[strcspn(line, "\n")] = '\0';
        sendto(fd, line, strlen(line), 0, (struct sockaddr *)&server, sizeof server);
        ssize_t n = recvfrom(fd, reply, sizeof reply - 1, 0, NULL, NULL);
        if (n < 0) {
            printf("No reply within 2 s (datagram or reply lost?)\n");
            continue;
        }
        reply[n] = '\0';
        printf("Reply: %s\n", reply);
    }
    close(fd);
    return 0;
}
