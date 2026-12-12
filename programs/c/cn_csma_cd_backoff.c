/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - IEEE 802.3 CSMA/CD with binary exponential backoff
 * Two stations sense the channel and transmit; on a collision each waits a
 * random number of slot times in [0, 2^k - 1] after the k-th collision
 * (k capped at 10, give up after 16 attempts). Also computes the minimum
 * frame size from the round-trip propagation delay.
 * Build: gcc -Wall -Wextra -std=c11 cn_csma_cd_backoff.c -o cn_csma_cd_backoff
 * Run:   ./cn_csma_cd_backoff
 */
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    srand(3);
    int attempts_a = 0, attempts_b = 0;
    int ready_a = 0, ready_b = 0;           /* slot at which each station may send */
    int done_a = 0, done_b = 0;

    for (int slot = 0; slot < 200 && !(done_a && done_b); slot++) {
        int a = !done_a && ready_a == slot;
        int b = !done_b && ready_b == slot;
        if (a && b) {                        /* both sense idle and transmit: collision */
            attempts_a++; attempts_b++;
            int ka = attempts_a < 10 ? attempts_a : 10, kb = attempts_b < 10 ? attempts_b : 10;
            int wa = rand() % (1 << ka), wb = rand() % (1 << kb);
            printf("slot %3d: COLLISION (jam). A waits %d slots (k=%d), B waits %d slots (k=%d)\n",
                   slot, wa, ka, wb, kb);
            ready_a = slot + 1 + wa;
            ready_b = slot + 1 + wb;
            if (attempts_a >= 16 || attempts_b >= 16) { printf("too many collisions, abort\n"); break; }
        } else if (a) {
            printf("slot %3d: station A transmits successfully\n", slot);
            done_a = 1;
            if (ready_b == slot) ready_b++;  /* B senses busy and defers */
        } else if (b) {
            printf("slot %3d: station B transmits successfully\n", slot);
            done_b = 1;
            if (ready_a == slot) ready_a++;
        }
    }

    /* minimum frame: transmission time >= round-trip time */
    double bandwidth = 10e6, length = 2500, speed = 2e8;   /* 10 Mbps, 2500 m */
    double rtt = 2 * length / speed;
    printf("\n10 Mbps, 2500 m cable: RTT = %.1f us -> minimum frame = %.0f bits (%.0f bytes)\n",
           rtt * 1e6, rtt * bandwidth, rtt * bandwidth / 8);
    printf("(Ethernet uses a 512-bit = 64-byte slot to leave margin for repeaters)\n");
    return 0;
}
