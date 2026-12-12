/* Course: CSC263 Computer Networks
 * Unit 6: Application Layer - DNS: forward and reverse lookup
 * getaddrinfo() resolves a host name to all its IPv4/IPv6 addresses (A and
 * AAAA records); getnameinfo() does a reverse (PTR) lookup of an address.
 * Build: gcc -Wall -Wextra -std=c11 cn_dns_lookup.c -o cn_dns_lookup
 * Run:   ./cn_dns_lookup [hostname ...]   (default: localhost example.com)
 */
#define _DEFAULT_SOURCE /* for NI_MAXHOST */
#include <arpa/inet.h>
#include <netdb.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>

static void lookup(const char *host) {
    struct addrinfo hints = {0}, *res;
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_STREAM;      /* avoid one entry per socket type */
    hints.ai_flags = AI_CANONNAME;

    printf("\nHost: %s\n", host);
    int err = getaddrinfo(host, NULL, &hints, &res);
    if (err != 0) {
        printf("  lookup failed: %s\n", gai_strerror(err));
        return;
    }
    if (res->ai_canonname) printf("  Canonical name: %s\n", res->ai_canonname);

    for (struct addrinfo *p = res; p; p = p->ai_next) {
        char ip[INET6_ADDRSTRLEN];
        void *a = p->ai_family == AF_INET
                      ? (void *)&((struct sockaddr_in *)p->ai_addr)->sin_addr
                      : (void *)&((struct sockaddr_in6 *)p->ai_addr)->sin6_addr;
        inet_ntop(p->ai_family, a, ip, sizeof ip);

        char name[NI_MAXHOST];   /* reverse lookup of this address */
        int r = getnameinfo(p->ai_addr, p->ai_addrlen, name, sizeof name, NULL, 0, NI_NAMEREQD);
        printf("  %-4s %-40s reverse: %s\n", p->ai_family == AF_INET ? "A" : "AAAA",
               ip, r == 0 ? name : "(no PTR record)");
    }
    freeaddrinfo(res);
}

int main(int argc, char *argv[]) {
    if (argc > 1)
        for (int i = 1; i < argc; i++) lookup(argv[i]);
    else {
        lookup("localhost");
        lookup("example.com");
    }
    return 0;
}
