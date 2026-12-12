/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - IPv6 addressing
 * Uses inet_pton()/inet_ntop() to validate IPv6 addresses, prints the full
 * (expanded) form and the compressed RFC 5952 form, and classifies the
 * address (loopback, link-local, unique local, multicast, global unicast,
 * IPv4-mapped).
 * Build: gcc -Wall -Wextra -std=c11 cn_ipv6_address.c -o cn_ipv6_address
 * Run:   ./cn_ipv6_address [address ...]
 */
#define _POSIX_C_SOURCE 200809L
#include <arpa/inet.h>
#include <stdio.h>
#include <string.h>

static void analyse(const char *s) {
    unsigned char a[16];
    printf("\n%s\n", s);
    if (inet_pton(AF_INET6, s, a) != 1) {
        printf("  INVALID IPv6 address\n");
        return;
    }
    printf("  Expanded:   ");
    for (int i = 0; i < 16; i += 2)
        printf("%02x%02x%s", a[i], a[i + 1], i < 14 ? ":" : "\n");
    char out[INET6_ADDRSTRLEN];
    inet_ntop(AF_INET6, a, out, sizeof out);
    printf("  Compressed: %s\n", out);

    static const unsigned char loop[16] = {[15] = 1};
    const char *type;
    if (memcmp(a, loop, 16) == 0) type = "loopback (::1)";
    else if (a[0] == 0xff) type = "multicast (ff00::/8)";
    else if (a[0] == 0xfe && (a[1] & 0xc0) == 0x80) type = "link-local unicast (fe80::/10)";
    else if ((a[0] & 0xfe) == 0xfc) type = "unique local (fc00::/7)";
    else if ((a[0] & 0xe0) == 0x20) type = "global unicast (2000::/3)";
    else if (memcmp(a, "\0\0\0\0\0\0\0\0\0\0\xff\xff", 12) == 0) type = "IPv4-mapped (::ffff:0:0/96)";
    else type = "other/reserved";
    printf("  Type:       %s\n", type);
    printf("  Network prefix (/64): ");
    for (int i = 0; i < 8; i += 2) printf("%x:", (a[i] << 8) | a[i + 1]);
    printf(":/64\n");
}

int main(int argc, char *argv[]) {
    const char *samples[] = {"2001:db8::1", "fe80::1c2a:3bff:fe4d:5e6f", "::1", "ff02::1",
                             "fd12:3456:789a:1::10", "::ffff:192.168.1.5",
                             "2001:0db8:0000:0000:0000:ff00:0042:8329", "2001:db8::g1"};
    if (argc > 1)
        for (int i = 1; i < argc; i++) analyse(argv[i]);
    else
        for (size_t i = 0; i < sizeof samples / sizeof samples[0]; i++) analyse(samples[i]);
    return 0;
}
