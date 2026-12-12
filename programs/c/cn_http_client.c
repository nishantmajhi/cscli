/* Course: CSC263 Computer Networks
 * Unit 6: Application Layer - Web & HTTP: a simple HTTP/1.1 client
 * Resolves the host with getaddrinfo(), opens a TCP connection to port 80,
 * sends a GET request and prints the status line, headers and the start of
 * the body. (Plain HTTP only; HTTPS needs TLS.)
 * Build: gcc -Wall -Wextra -std=c11 cn_http_client.c -o cn_http_client
 * Run:   ./cn_http_client [host] [path] [port]   (default example.com / 80)
 */
#define _POSIX_C_SOURCE 200809L
#include <netdb.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    const char *host = argc > 1 ? argv[1] : "example.com";
    const char *path = argc > 2 ? argv[2] : "/";
    const char *port = argc > 3 ? argv[3] : "80";

    struct addrinfo hints = {0}, *res;
    hints.ai_family = AF_UNSPEC;          /* IPv4 or IPv6 */
    hints.ai_socktype = SOCK_STREAM;
    int err = getaddrinfo(host, port, &hints, &res);
    if (err != 0) {
        fprintf(stderr, "getaddrinfo: %s\n", gai_strerror(err));
        return 1;
    }

    int fd = -1;
    for (struct addrinfo *p = res; p; p = p->ai_next) {  /* try each address */
        fd = socket(p->ai_family, p->ai_socktype, p->ai_protocol);
        if (fd < 0) continue;
        if (connect(fd, p->ai_addr, p->ai_addrlen) == 0) break;
        close(fd);
        fd = -1;
    }
    freeaddrinfo(res);
    if (fd < 0) { fprintf(stderr, "Could not connect to %s:%s\n", host, port); return 1; }

    char request[512];
    int len = snprintf(request, sizeof request,
                       "GET %s HTTP/1.1\r\n"
                       "Host: %s\r\n"              /* mandatory in HTTP/1.1 */
                       "User-Agent: cn-http-client/1.0\r\n"
                       "Accept: */*\r\n"
                       "Connection: close\r\n"     /* server closes after the reply */
                       "\r\n", path, host);
    printf(">>> Request:\n%s", request);
    send(fd, request, (size_t)len, 0);

    printf("<<< Response:\n");
    char buf[4096];
    ssize_t n;
    long total = 0;
    while ((n = recv(fd, buf, sizeof buf, 0)) > 0) {
        if (total < 2000)                          /* print only the beginning */
            fwrite(buf, 1, (size_t)(total + n > 2000 ? 2000 - total : n), stdout);
        total += n;
    }
    printf("\n<<< [%ld bytes received in total]\n", total);
    close(fd);
    return 0;
}
