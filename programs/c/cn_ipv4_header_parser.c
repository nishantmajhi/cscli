/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - IPv4 datagram format
 * Decodes a captured 20-byte IPv4 header (as seen in Wireshark): version,
 * IHL, DSCP, total length, identification, flags, fragment offset, TTL,
 * protocol, header checksum (verified) and addresses. Then decodes the
 * TCP header that follows.
 * Build: gcc -Wall -Wextra -std=c11 cn_ipv4_header_parser.c -o cn_ipv4_header_parser
 * Run:   ./cn_ipv4_header_parser
 */
#include <stdint.h>
#include <stdio.h>

static uint16_t be16(const uint8_t *p) { return (uint16_t)(p[0] << 8 | p[1]); }

static uint16_t ip_checksum(const uint8_t *h, int len) {
    uint32_t sum = 0;
    for (int i = 0; i < len; i += 2) sum += be16(h + i);
    while (sum >> 16) sum = (sum & 0xFFFF) + (sum >> 16);
    return (uint16_t)~sum;
}

int main(void) {
    /* IPv4 + TCP SYN packet bytes (192.168.1.10 -> 93.184.216.34:80) */
    uint8_t pkt[] = {
        0x45, 0x00, 0x00, 0x28, 0x1c, 0x46, 0x40, 0x00, 0x40, 0x06, 0x00, 0x00,
        0xc0, 0xa8, 0x01, 0x0a, 0x5d, 0xb8, 0xd8, 0x22,
        /* TCP header */
        0xd4, 0x31, 0x00, 0x50, 0x00, 0x00, 0x03, 0xe8, 0x00, 0x00, 0x00, 0x00,
        0x50, 0x02, 0xfa, 0xf0, 0x00, 0x00, 0x00, 0x00};
    /* fill in a correct header checksum as the sender would */
    uint16_t cs = ip_checksum(pkt, 20);
    pkt[10] = (uint8_t)(cs >> 8);
    pkt[11] = (uint8_t)cs;

    const uint8_t *ip = pkt;
    int ihl = (ip[0] & 0x0F) * 4;
    uint16_t flags_frag = be16(ip + 6);
    printf("IPv4 header\n");
    printf("  Version          : %d\n", ip[0] >> 4);
    printf("  Header length    : %d bytes (IHL %d)\n", ihl, ip[0] & 0x0F);
    printf("  DSCP / ECN       : %d / %d\n", ip[1] >> 2, ip[1] & 3);
    printf("  Total length     : %d\n", be16(ip + 2));
    printf("  Identification   : 0x%04x\n", be16(ip + 4));
    printf("  Flags            : DF=%d MF=%d\n", (flags_frag >> 14) & 1, (flags_frag >> 13) & 1);
    printf("  Fragment offset  : %d (x8 bytes)\n", flags_frag & 0x1FFF);
    printf("  TTL              : %d\n", ip[8]);
    printf("  Protocol         : %d (%s)\n", ip[9],
           ip[9] == 6 ? "TCP" : ip[9] == 17 ? "UDP" : ip[9] == 1 ? "ICMP" : "other");
    printf("  Header checksum  : 0x%04x (%s)\n", be16(ip + 10),
           ip_checksum(ip, ihl) == 0 ? "valid" : "INVALID");
    printf("  Source           : %d.%d.%d.%d\n", ip[12], ip[13], ip[14], ip[15]);
    printf("  Destination      : %d.%d.%d.%d\n", ip[16], ip[17], ip[18], ip[19]);

    const uint8_t *tcp = pkt + ihl;
    uint8_t fl = tcp[13];
    printf("TCP header\n");
    printf("  Ports            : %d -> %d\n", be16(tcp), be16(tcp + 2));
    printf("  Sequence number  : %u\n", (unsigned)(be16(tcp + 4) << 16 | be16(tcp + 6)));
    printf("  Header length    : %d bytes\n", (tcp[12] >> 4) * 4);
    printf("  Flags            :%s%s%s%s%s%s\n", fl & 0x20 ? " URG" : "", fl & 0x10 ? " ACK" : "",
           fl & 0x08 ? " PSH" : "", fl & 0x04 ? " RST" : "", fl & 0x02 ? " SYN" : "",
           fl & 0x01 ? " FIN" : "");
    printf("  Window           : %d\n", be16(tcp + 14));
    return 0;
}
