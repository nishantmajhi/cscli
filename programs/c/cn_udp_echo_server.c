/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Socket programming: UDP echo server
 * Connectionless server: no listen/accept. recvfrom() returns each datagram
 * together with the sender's address, and sendto() replies to that address.
 * Build: gcc -Wall -Wextra -std=c11 cn_udp_echo_server.c -o cn_udp_echo_server
 * Run:   ./cn_udp_echo_server [port]   (default 9001; pair: cn_udp_echo_client)
 */
#define _POSIX_C_SOURCE 200809L
#include <arpa/inet.h>
#include <ctype.h>
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    int port = argc > 1 ? atoi(argv[1]) : 9001;
    int fd = socket(AF_INET, SOCK_DGRAM, 0);         /* UDP socket */
    if (fd < 0) { perror("socket"); return 1; }

    struct sockaddr_in addr;
    memset(&addr, 0, sizeof addr);
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = htons((unsigned short)port);
    if (bind(fd, (struct sockaddr *)&addr, sizeof addr) < 0) { perror("bind"); return 1; }
    printf("UDP echo server on port %d\n", port);
    fflush(stdout);

    for (;;) {
        char buf[1500];                              /* one Ethernet MTU */
        struct sockaddr_in client;
        socklen_t len = sizeof client;
        ssize_t n = recvfrom(fd, buf, sizeof buf, 0, (struct sockaddr *)&client, &len);
        if (n < 0) { perror("recvfrom"); continue; }

        char ip[INET_ADDRSTRLEN];
        inet_ntop(AF_INET, &client.sin_addr, ip, sizeof ip);
        printf("Datagram from %s:%d (%zd bytes): %.*s\n", ip, ntohs(client.sin_port),
               n, (int)n, buf);
        fflush(stdout);
        for (ssize_t i = 0; i < n; i++)              /* reply in upper case */
            buf[i] = (char)toupper((unsigned char)buf[i]);
        sendto(fd, buf, (size_t)n, 0, (struct sockaddr *)&client, len);
    }
}
