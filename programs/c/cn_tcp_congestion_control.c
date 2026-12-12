/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - TCP congestion control (Tahoe and Reno)
 * Traces cwnd per RTT: slow start doubles cwnd up to ssthresh, congestion
 * avoidance adds 1 MSS per RTT (additive increase). On a timeout cwnd
 * restarts at 1 (Tahoe and Reno); on 3 duplicate ACKs Reno halves cwnd
 * (fast recovery) while Tahoe restarts at 1.
 * Build: gcc -Wall -Wextra -std=c11 cn_tcp_congestion_control.c -o cn_tcp_congestion_control
 * Run:   ./cn_tcp_congestion_control
 */
#include <stdio.h>

enum event { NONE, TIMEOUT, DUP_ACK3 };

static void run(const char *name, int reno, const enum event *ev, int rounds) {
    int cwnd = 1, ssthresh = 16;
    printf("\n%s\nRTT  cwnd  ssthresh  phase\n", name);
    for (int t = 0; t < rounds; t++) {
        const char *phase = cwnd < ssthresh ? "slow start" : "congestion avoidance";
        printf("%3d  %4d  %8d  %s", t, cwnd, ssthresh, phase);
        if (ev[t] == TIMEOUT) {
            printf("  <- TIMEOUT\n");
            ssthresh = cwnd / 2 > 1 ? cwnd / 2 : 2;
            cwnd = 1;
        } else if (ev[t] == DUP_ACK3) {
            printf("  <- 3 duplicate ACKs\n");
            ssthresh = cwnd / 2 > 1 ? cwnd / 2 : 2;
            cwnd = reno ? ssthresh : 1;     /* Reno: fast recovery (multiplicative decrease) */
        } else {
            printf("\n");
            if (cwnd < ssthresh) {          /* slow start: double, but stop at ssthresh */
                cwnd *= 2;
                if (cwnd > ssthresh) cwnd = ssthresh;
            } else {
                cwnd += 1;                  /* congestion avoidance: additive increase */
            }
        }
    }
}

int main(void) {
    enum event ev[22] = {NONE};
    ev[8] = DUP_ACK3;      /* loss detected by duplicate ACKs */
    ev[16] = TIMEOUT;      /* loss detected by timeout */
    run("TCP Tahoe", 0, ev, 22);
    run("TCP Reno", 1, ev, 22);
    return 0;
}
