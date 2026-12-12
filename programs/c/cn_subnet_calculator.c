/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - Classless addressing (CIDR) subnet calculator
 * For an address/prefix such as 192.168.10.77/26, computes the subnet mask,
 * wildcard, network address, broadcast address, first/last usable host and
 * number of hosts, using bitwise AND/OR on 32-bit integers.
 * Build: gcc -Wall -Wextra -std=c11 cn_subnet_calculator.c -o cn_subnet_calculator
 * Run:   ./cn_subnet_calculator [a.b.c.d/prefix]   (default: three samples)
 */
#include <stdint.h>
#include <stdio.h>

static void print_ip(const char *label, uint32_t ip) {
    printf("  %-18s %u.%u.%u.%u\n", label, ip >> 24, (ip >> 16) & 255, (ip >> 8) & 255, ip & 255);
}

static void calc(const char *cidr) {
    unsigned a, b, c, d, prefix;
    char extra;
    if (sscanf(cidr, "%u.%u.%u.%u/%u%c", &a, &b, &c, &d, &prefix, &extra) != 5 ||
        a > 255 || b > 255 || c > 255 || d > 255 || prefix > 32) {
        printf("\n%s: invalid, expected a.b.c.d/prefix\n", cidr);
        return;
    }
    uint32_t ip = (a << 24) | (b << 16) | (c << 8) | d;
    uint32_t mask = prefix == 0 ? 0 : 0xFFFFFFFFu << (32 - prefix); /* prefix ones */
    uint32_t network = ip & mask;
    uint32_t broadcast = network | ~mask;

    printf("\n%s\n", cidr);
    print_ip("Subnet mask:", mask);
    print_ip("Wildcard mask:", ~mask);
    print_ip("Network address:", network);
    print_ip("Broadcast address:", broadcast);
    if (prefix <= 30) {
        print_ip("First host:", network + 1);
        print_ip("Last host:", broadcast - 1);
        printf("  %-18s %lu\n", "Usable hosts:", (1UL << (32 - prefix)) - 2);
    } else {
        printf("  /%u: point-to-point or single host, no separate network/broadcast\n", prefix);
    }
}

int main(int argc, char *argv[]) {
    if (argc > 1)
        for (int i = 1; i < argc; i++) calc(argv[i]);
    else {
        calc("192.168.10.77/26");
        calc("172.16.45.200/20");
        calc("10.0.0.1/8");
    }
    return 0;
}
