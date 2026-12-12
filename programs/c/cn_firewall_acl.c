/* Course: CSC263 Computer Networks
 * Unit 4: Network Layer - Security concepts: firewall / router ACL
 * Simulates an extended access control list: rules are checked top-down,
 * the first matching rule decides (permit/deny), and an implicit "deny any"
 * ends the list. Matching uses network/wildcard style masks.
 * Build: gcc -Wall -Wextra -std=c11 cn_firewall_acl.c -o cn_firewall_acl
 * Run:   ./cn_firewall_acl
 */
#include <stdint.h>
#include <stdio.h>

#define IP(a, b, c, d) ((uint32_t)(a) << 24 | (uint32_t)(b) << 16 | (uint32_t)(c) << 8 | (uint32_t)(d))
#define ANY_PORT 0

enum proto { ANY, TCP, UDP, ICMP };
static const char *pname[] = {"any", "tcp", "udp", "icmp"};

struct rule {
    int permit;
    enum proto proto;
    uint32_t src, src_mask, dst, dst_mask;   /* mask: 1 bits must match */
    int dport;
};

struct packet { enum proto proto; uint32_t src, dst; int dport; };

static int matches(const struct rule *r, const struct packet *p) {
    return (r->proto == ANY || r->proto == p->proto) &&
           (p->src & r->src_mask) == (r->src & r->src_mask) &&
           (p->dst & r->dst_mask) == (r->dst & r->dst_mask) &&
           (r->dport == ANY_PORT || r->dport == p->dport);
}

static void ipstr(uint32_t ip, char *s) {
    sprintf(s, "%u.%u.%u.%u", ip >> 24, (ip >> 16) & 255, (ip >> 8) & 255, ip & 255);
}

int main(void) {
    uint32_t m24 = 0xFFFFFF00, host = 0xFFFFFFFF;
    struct rule acl[] = {
        {1, TCP, IP(192, 168, 1, 0), m24, IP(10, 0, 0, 80), host, 80},   /* LAN -> web server HTTP */
        {1, TCP, IP(192, 168, 1, 0), m24, IP(10, 0, 0, 80), host, 443},  /* LAN -> web server HTTPS */
        {0, TCP, 0, 0, IP(10, 0, 0, 80), host, 22},                      /* nobody may SSH to it */
        {1, UDP, IP(192, 168, 1, 0), m24, IP(10, 0, 0, 53), host, 53},   /* DNS */
        {0, ICMP, 0, 0, 0, 0, ANY_PORT},                                 /* block ping */
        {1, TCP, IP(192, 168, 1, 50), host, 0, 0, ANY_PORT},             /* admin PC: any TCP */
    };
    int nrules = sizeof acl / sizeof acl[0];

    struct packet tests[] = {
        {TCP, IP(192, 168, 1, 20), IP(10, 0, 0, 80), 80},
        {TCP, IP(172, 16, 0, 5), IP(10, 0, 0, 80), 80},
        {TCP, IP(192, 168, 1, 50), IP(10, 0, 0, 80), 22},
        {UDP, IP(192, 168, 1, 20), IP(10, 0, 0, 53), 53},
        {ICMP, IP(192, 168, 1, 20), IP(10, 0, 0, 80), 0},
        {TCP, IP(192, 168, 1, 50), IP(10, 0, 0, 25), 25},
    };

    printf("Packet                                         Decision\n");
    for (size_t i = 0; i < sizeof tests / sizeof tests[0]; i++) {
        char s[16], d[16];
        ipstr(tests[i].src, s);
        ipstr(tests[i].dst, d);
        int decision = 0, rule = -1;                 /* implicit deny */
        for (int r = 0; r < nrules; r++)
            if (matches(&acl[r], &tests[i])) { decision = acl[r].permit; rule = r + 1; break; }
        printf("%-4s %-15s -> %-15s port %-4d  %s ", pname[tests[i].proto], s, d,
               tests[i].dport, decision ? "PERMIT" : "DENY  ");
        if (rule > 0) printf("(rule %d)\n", rule);
        else printf("(implicit deny)\n");
    }
    return 0;
}
