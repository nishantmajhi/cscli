/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Sliding window: Go-Back-N ARQ
 * The sender may have up to W unacknowledged frames. The receiver accepts
 * only the next in-order frame and sends cumulative ACKs. When a frame is
 * lost, the sender times out and resends that frame and all after it.
 * Build: gcc -Wall -Wextra -std=c11 cn_go_back_n.c -o cn_go_back_n
 * Run:   ./cn_go_back_n [frames] [window]   (default 10 4; frames 2 and 7 are lost once)
 */
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    int total = argc > 1 ? atoi(argv[1]) : 10;
    int window = argc > 2 ? atoi(argv[2]) : 4;
    int lost_once[64] = {0};
    if (total > 63) total = 63;
    if (total > 2) lost_once[2] = 1;   /* these frames are lost on their first try */
    if (total > 7) lost_once[7] = 1;

    int base = 0, next = 0, expected = 0, sent = 0;
    while (base < total) {
        /* send everything the window allows */
        while (next < base + window && next < total) {
            sent++;
            if (lost_once[next]) {
                printf("Send frame %d  -> LOST\n", next);
                lost_once[next] = 0;
            } else if (next == expected) {
                printf("Send frame %d  -> received, ACK %d\n", next, next + 1);
                expected++;
            } else {
                printf("Send frame %d  -> out of order, discarded (receiver wants %d)\n", next, expected);
            }
            next++;
        }
        /* cumulative ACK slides the window */
        if (expected > base) {
            printf("  window slides: base %d -> %d\n", base, expected);
            base = expected;
        } else {
            printf("  TIMEOUT for frame %d: go back and resend %d..%d\n", base, base, next - 1);
            next = base;
        }
    }
    printf("\n%d frames delivered, %d transmissions\n", total, sent);
    return 0;
}
