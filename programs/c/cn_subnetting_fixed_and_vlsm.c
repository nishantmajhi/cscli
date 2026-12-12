/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - Subnetting: fixed-length subnets and VLSM
 * Part 1 divides 192.168.1.0/24 into 4 equal subnets. Part 2 uses VLSM to
 * give departments needing 100, 50, 25 and 2 hosts the smallest block each,
 * allocating largest requirement first.
 * Build: gcc -Wall -Wextra -std=c11 cn_subnetting_fixed_and_vlsm.c -o cn_subnetting_fixed_and_vlsm
 * Run:   ./cn_subnetting_fixed_and_vlsm
 */
#include <stdint.h>
#include <stdio.h>

static void ip_str(uint32_t ip, char *out) {
    sprintf(out, "%u.%u.%u.%u", ip >> 24, (ip >> 16) & 255, (ip >> 8) & 255, ip & 255);
}

static void show(const char *name, uint32_t net, int prefix) {
    uint32_t size = 1u << (32 - prefix);
    char n[16], f[16], l[16], b[16];
    ip_str(net, n); ip_str(net + 1, f); ip_str(net + size - 2, l); ip_str(net + size - 1, b);
    printf("%-10s %15s/%-2d  hosts %-4u  %s - %s  bcast %s\n", name, n, prefix, size - 2, f, l, b);
}

int main(void) {
    uint32_t base = (192u << 24) | (168u << 16) | (1u << 8);   /* 192.168.1.0/24 */

    printf("Fixed-length subnetting of 192.168.1.0/24 into 4 subnets\n");
    printf("borrow 2 bits -> /26, block size 64\n");
    for (int i = 0; i < 4; i++) {
        char name[16];
        sprintf(name, "Subnet %d", i + 1);
        show(name, base + (uint32_t)i * 64, 26);
    }

    printf("\nVLSM of 192.168.1.0/24 (requirements sorted largest first)\n");
    const char *dept[] = {"Sales", "Admin", "Lab", "WAN link"};
    int need[] = {100, 50, 25, 2};
    uint32_t next = base;
    for (int i = 0; i < 4; i++) {
        int host_bits = 1;
        while ((1 << host_bits) - 2 < need[i]) host_bits++;  /* smallest block that fits */
        show(dept[i], next, 32 - host_bits);
        next += 1u << host_bits;
    }
    char left[16];
    ip_str(next, left);
    printf("Unallocated space starts at %s\n", left);
    return 0;
}
