/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - Classful IPv4 addressing
 * Validates dotted-decimal IPv4 addresses and reports the class (A-E),
 * default mask, network/host part, and whether the address is private,
 * loopback, broadcast or multicast.
 * Build: gcc -Wall -Wextra -std=c11 cn_ipv4_class_validation.c -o cn_ipv4_class_validation
 * Run:   ./cn_ipv4_class_validation [address ...]   (default: built-in samples)
 */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>

/* parse "a.b.c.d" strictly: 4 decimal octets 0-255, no extra characters */
static int parse_ipv4(const char *s, int oct[4]) {
    for (int i = 0; i < 4; i++) {
        if (!isdigit((unsigned char)*s)) return 0;
        int val = 0, digits = 0;
        while (isdigit((unsigned char)*s)) {
            val = val * 10 + (*s++ - '0');
            if (++digits > 3 || val > 255) return 0;
        }
        oct[i] = val;
        if (i < 3) {
            if (*s != '.') return 0;
            s++;
        }
    }
    return *s == '\0';
}

static void analyse(const char *addr) {
    int o[4];
    printf("%-18s ", addr);
    if (!parse_ipv4(addr, o)) {
        printf("INVALID\n");
        return;
    }
    char cls;
    const char *mask = "-";
    if (o[0] < 128) { cls = 'A'; mask = "255.0.0.0"; }
    else if (o[0] < 192) { cls = 'B'; mask = "255.255.0.0"; }
    else if (o[0] < 224) { cls = 'C'; mask = "255.255.255.0"; }
    else if (o[0] < 240) cls = 'D';      /* multicast */
    else cls = 'E';                      /* reserved / experimental */

    printf("class %c  mask %-14s", cls, mask);
    if (cls == 'A') printf(" net %d.0.0.0", o[0]);
    if (cls == 'B') printf(" net %d.%d.0.0", o[0], o[1]);
    if (cls == 'C') printf(" net %d.%d.%d.0", o[0], o[1], o[2]);

    if (o[0] == 10 || (o[0] == 172 && o[1] >= 16 && o[1] <= 31) || (o[0] == 192 && o[1] == 168))
        printf("  [private, RFC 1918]");
    if (o[0] == 127) printf("  [loopback]");
    if (o[0] == 169 && o[1] == 254) printf("  [link-local]");
    if (cls == 'D') printf("  [multicast]");
    if (o[0] == 255 && o[1] == 255 && o[2] == 255 && o[3] == 255) printf("  [limited broadcast]");
    if (o[0] == 0) printf("  [this network]");
    printf("\n");
}

int main(int argc, char *argv[]) {
    const char *samples[] = {"10.1.2.3", "172.20.5.9", "192.168.1.1", "8.8.8.8",
                             "130.45.6.7", "224.0.0.5", "245.1.1.1", "127.0.0.1",
                             "255.255.255.255", "256.1.1.1", "192.168.1", "1.2.3.4.5",
                             "01.2.3.x"};
    if (argc > 1)
        for (int i = 1; i < argc; i++) analyse(argv[i]);
    else
        for (size_t i = 0; i < sizeof samples / sizeof samples[0]; i++) analyse(samples[i]);
    return 0;
}
