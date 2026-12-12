/* Course: CSC263 Computer Networks
 * Unit 6: Application Layer - File transfer over TCP (client)
 * Requests a file from cn_tcp_file_server and saves it locally as
 * "received_<name>", checking that the byte count matches the header.
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_file_client.c -o cn_tcp_file_client
 * Run:   ./cn_tcp_file_client <file-name> [server-ip] [port]   (default 127.0.0.1 9003)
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
    if (argc < 2) {
        fprintf(stderr, "Usage: %s <file-name> [server-ip] [port]\n", argv[0]);
        return 1;
    }
    const char *name = argv[1];
    const char *ip = argc > 2 ? argv[2] : "127.0.0.1";
    int port = argc > 3 ? atoi(argv[3]) : 9003;

    int fd = socket(AF_INET, SOCK_STREAM, 0);
    struct sockaddr_in srv = {0};
    srv.sin_family = AF_INET;
    srv.sin_port = htons((unsigned short)port);
    inet_pton(AF_INET, ip, &srv.sin_addr);
    if (connect(fd, (struct sockaddr *)&srv, sizeof srv) < 0) { perror("connect"); return 1; }

    char req[300];
    int rl = snprintf(req, sizeof req, "%s\n", name);
    send(fd, req, (size_t)rl, 0);

    /* read the header line */
    char header[128];
    size_t hl = 0;
    while (hl < sizeof header - 1) {
        char c;
        if (recv(fd, &c, 1, 0) <= 0) break;
        if (c == '\n') break;
        header[hl++] = c;
    }
    header[hl] = '\0';
    long size;
    if (sscanf(header, "OK %ld", &size) != 1) {
        printf("Server: %s\n", header);
        close(fd);
        return 1;
    }

    char out_name[300];
    snprintf(out_name, sizeof out_name, "received_%s", name);
    FILE *out = fopen(out_name, "wb");
    if (!out) { perror(out_name); return 1; }
    long got = 0;
    char buf[4096];
    ssize_t n;
    while (got < size && (n = recv(fd, buf, sizeof buf, 0)) > 0) {
        fwrite(buf, 1, (size_t)n, out);
        got += n;
    }
    fclose(out);
    close(fd);
    printf("Expected %ld bytes, received %ld bytes -> saved as %s%s\n", size, got,
           out_name, got == size ? "" : " (INCOMPLETE)");
    return got == size ? 0 : 1;
}
