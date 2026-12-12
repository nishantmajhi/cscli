/* Course: CSC263 Computer Networks
 * Unit 6: Application Layer - Web & HTTP: a minimal web server
 * Parses the request line of each HTTP request and answers "/" with a small
 * HTML page, "/time" with the server time, and anything else with 404.
 * Shows status lines, headers (Content-Type, Content-Length) and the body.
 * Build: gcc -Wall -Wextra -std=c11 cn_http_server.c -o cn_http_server
 * Run:   ./cn_http_server [port]   (default 8080; then open http://localhost:8080/
 *        or run ./cn_http_client localhost / 8080)
 */
#define _POSIX_C_SOURCE 200809L
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <time.h>
#include <unistd.h>

static void reply(int fd, const char *status, const char *type, const char *body) {
    char header[256];
    int h = snprintf(header, sizeof header,
                     "HTTP/1.1 %s\r\nContent-Type: %s\r\nContent-Length: %zu\r\n"
                     "Server: cn-http-server\r\nConnection: close\r\n\r\n",
                     status, type, strlen(body));
    send(fd, header, (size_t)h, 0);
    send(fd, body, strlen(body), 0);
}

int main(int argc, char *argv[]) {
    int port = argc > 1 ? atoi(argv[1]) : 8080;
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
    printf("HTTP server on http://localhost:%d/\n", port);
    fflush(stdout);

    for (;;) {
        int c = accept(lfd, NULL, NULL);
        if (c < 0) continue;
        char req[2048];
        ssize_t n = recv(c, req, sizeof req - 1, 0);
        if (n <= 0) { close(c); continue; }
        req[n] = '\0';

        char method[16] = "", path[256] = "";
        sscanf(req, "%15s %255s", method, path);   /* e.g. "GET /time HTTP/1.1" */
        printf("%s %s\n", method, path);
        fflush(stdout);

        if (strcmp(method, "GET") != 0) {
            reply(c, "405 Method Not Allowed", "text/plain", "Only GET is supported\n");
        } else if (strcmp(path, "/") == 0) {
            reply(c, "200 OK", "text/html",
                  "<html><body><h1>Hello from a C web server</h1>"
                  "<p>Try <a href=\"/time\">/time</a></p></body></html>\n");
        } else if (strcmp(path, "/time") == 0) {
            char body[64];
            time_t now = time(NULL);
            strftime(body, sizeof body, "%Y-%m-%d %H:%M:%S\n", localtime(&now));
            reply(c, "200 OK", "text/plain", body);
        } else {
            reply(c, "404 Not Found", "text/plain", "404: page not found\n");
        }
        close(c);
    }
}
