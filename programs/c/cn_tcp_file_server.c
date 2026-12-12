/* Course: CSC263 Computer Networks
 * Unit 6: Application Layer - File transfer over TCP (server)
 * Simple protocol: the client sends a file name terminated by '\n'; the
 * server replies "OK <size>\n" followed by the file bytes, or "ERR ...\n".
 * Only plain names in the server's current directory are allowed.
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_file_server.c -o cn_tcp_file_server
 * Run:   ./cn_tcp_file_server [port]   (default 9003; pair: cn_tcp_file_client)
 */
#define _POSIX_C_SOURCE 200809L
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <unistd.h>

static void serve(int conn) {
    char name[256];
    size_t len = 0;
    /* read the request line one byte at a time up to '\n' */
    while (len < sizeof name - 1) {
        char c;
        if (recv(conn, &c, 1, 0) <= 0) return;
        if (c == '\n') break;
        name[len++] = c;
    }
    name[len] = '\0';
    printf("Request for \"%s\"\n", name);

    char header[64];
    if (len == 0 || strchr(name, '/') || strcmp(name, "..") == 0) {
        send(conn, "ERR invalid file name\n", 22, 0);
        return;
    }
    FILE *f = fopen(name, "rb");
    struct stat st;
    if (!f || stat(name, &st) != 0 || !S_ISREG(st.st_mode)) {
        send(conn, "ERR file not found\n", 19, 0);
        if (f) fclose(f);
        return;
    }
    int h = snprintf(header, sizeof header, "OK %ld\n", (long)st.st_size);
    send(conn, header, (size_t)h, 0);

    char buf[4096];
    size_t n, total = 0;
    while ((n = fread(buf, 1, sizeof buf, f)) > 0) {
        send(conn, buf, n, 0);
        total += n;
    }
    fclose(f);
    printf("Sent %zu bytes\n", total);
}

int main(int argc, char *argv[]) {
    int port = argc > 1 ? atoi(argv[1]) : 9003;
    int lfd = socket(AF_INET, SOCK_STREAM, 0);
    int yes = 1;
    setsockopt(lfd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);
    struct sockaddr_in addr = {0};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = htons((unsigned short)port);
    if (bind(lfd, (struct sockaddr *)&addr, sizeof addr) < 0 || listen(lfd, 5) < 0) {
        perror("bind/listen");
        return 1;
    }
    printf("File server on port %d, serving files from the current directory\n", port);
    fflush(stdout);
    for (;;) {
        int conn = accept(lfd, NULL, NULL);
        if (conn < 0) continue;
        serve(conn);
        fflush(stdout);
        close(conn);
    }
}
