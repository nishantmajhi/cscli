/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Sliding window: Selective Repeat ARQ
 * The receiver buffers out-of-order frames inside its window and ACKs each
 * frame individually; the sender retransmits only frames whose own timer
 * expires. Compare the number of transmissions with cn_go_back_n.
 * Build: gcc -Wall -Wextra -std=c11 cn_selective_repeat.c -o cn_selective_repeat
 * Run:   ./cn_selective_repeat [frames] [window]   (default 10 4; frames 2 and 7 lost once)
 */
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    int total = argc > 1 ? atoi(argv[1]) : 10;
    int window = argc > 2 ? atoi(argv[2]) : 4;
    if (total > 63) total = 63;
    int lost_once[64] = {0}, acked[64] = {0}, buffered[64] = {0};
    if (total > 2) lost_once[2] = 1;
    if (total > 7) lost_once[7] = 1;

    int base = 0, rcv_base = 0, sent = 0;
    while (base < total) {
        for (int f = base; f < base + window && f < total; f++) {
            if (acked[f]) continue;             /* only unacknowledged frames */
            sent++;
            if (lost_once[f]) {
                printf("Send frame %d -> LOST (its timer will expire)\n", f);
                lost_once[f] = 0;
                continue;
            }
            buffered[f] = 1;
            acked[f] = 1;
            printf("Send frame %d -> received%s, ACK %d\n", f,
                   f == rcv_base ? "" : " and buffered (out of order)", f);
            /* receiver delivers any in-order frames to the network layer */
            while (rcv_base < total && buffered[rcv_base]) {
                printf("  receiver delivers frame %d\n", rcv_base);
                rcv_base++;
            }
        }
        while (base < total && acked[base]) base++;   /* sender window slides */
        if (base < total) printf("  sender window now starts at %d\n", base);
    }
    printf("\n%d frames delivered, %d transmissions\n", total, sent);
    return 0;
}
