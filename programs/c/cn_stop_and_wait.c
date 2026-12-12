/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Flow control: Stop-and-Wait ARQ
 * Simulation: the sender transmits one frame (sequence 0/1) and waits for
 * its ACK; lost frames or lost ACKs cause a timeout and retransmission. The
 * receiver uses the sequence number to discard duplicates. Losses are
 * pseudo-random with a fixed seed so the run is repeatable.
 * Build: gcc -Wall -Wextra -std=c11 cn_stop_and_wait.c -o cn_stop_and_wait
 * Run:   ./cn_stop_and_wait [frames] [loss-percent]   (default 5 30)
 */
#include <stdio.h>
#include <stdlib.h>

static int lost(int percent) { return rand() % 100 < percent; }

int main(int argc, char *argv[]) {
    int frames = argc > 1 ? atoi(argv[1]) : 5;
    int loss = argc > 2 ? atoi(argv[2]) : 30;
    srand(7);

    int seq = 0, expected = 0, transmissions = 0;
    for (int f = 1; f <= frames; f++) {
        for (;;) {
            transmissions++;
            printf("Sender  : send frame %d (seq %d)\n", f, seq);
            if (lost(loss)) {
                printf("          ... frame lost, timeout -> retransmit\n");
                continue;
            }
            if (seq == expected) {
                printf("Receiver: got seq %d, deliver frame %d, send ACK %d\n", seq, f, 1 - seq);
                expected = 1 - expected;
            } else {
                printf("Receiver: duplicate seq %d discarded, resend ACK %d\n", seq, expected);
            }
            if (lost(loss)) {
                printf("          ... ACK lost, timeout -> retransmit\n");
                continue;
            }
            printf("Sender  : ACK received\n");
            break;
        }
        seq = 1 - seq;
    }
    printf("\n%d frames delivered with %d transmissions (efficiency %.0f%%)\n", frames,
           transmissions, 100.0 * frames / transmissions);
    return 0;
}
