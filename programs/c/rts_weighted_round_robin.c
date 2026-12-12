/* Course: CSC485 Real Time Systems
 * Unit 8: Real-time communication - weighted round-robin service discipline
 * A switch output link serves several real-time connections. Each round
 * gives connection i up to w_i packet slots, so each connection gets a
 * guaranteed share w_i / sum(w) of the bandwidth and a bounded delay of
 * at most one round length. Simulates queues and reports per-flow delay.
 * Build: gcc -Wall -Wextra -std=c11 rts_weighted_round_robin.c -o rts_weighted_round_robin
 * Run:   ./rts_weighted_round_robin
 */
#include <stdio.h>

#define FLOWS 3
#define SLOTS 24
#define MAXQ 64

int main(void) {
    const char *name[FLOWS] = {"audio", "video", "data"};
    int weight[FLOWS] = {1, 3, 2};
    /* packets arriving per flow at each slot (periodic real-time traffic + burst) */
    int queue[FLOWS][MAXQ], head[FLOWS] = {0}, tail[FLOWS] = {0};
    long total_delay[FLOWS] = {0};
    int served[FLOWS] = {0}, max_delay[FLOWS] = {0};

    int round_len = 0;
    for (int i = 0; i < FLOWS; i++) round_len += weight[i];
    printf("Weights audio:video:data = 1:3:2, round length = %d slots\n", round_len);
    printf("Guaranteed shares: ");
    for (int i = 0; i < FLOWS; i++) printf("%s %.0f%%  ", name[i], 100.0 * weight[i] / round_len);
    printf("\n\nslot: ");

    int flow = 0, used = 0;
    for (int t = 0; t < SLOTS; t++) {
        if (t % 6 == 0) queue[0][tail[0]++] = t;                   /* audio: 1 pkt / 6 slots */
        if (t % 2 == 0) queue[1][tail[1]++] = t;                   /* video: 1 pkt / 2 slots */
        if (t < 4) { queue[2][tail[2]++] = t; queue[2][tail[2]++] = t; }   /* data burst */

        /* find the next flow that still has credit in this round and a packet */
        int tries = 0;
        while (tries <= FLOWS && (used >= weight[flow] || head[flow] == tail[flow])) {
            flow = (flow + 1) % FLOWS;
            used = 0;
            tries++;
        }
        if (head[flow] == tail[flow]) { printf("-"); continue; }    /* nothing to send */
        int arrival = queue[flow][head[flow]++];
        int delay = t - arrival;
        total_delay[flow] += delay;
        if (delay > max_delay[flow]) max_delay[flow] = delay;
        served[flow]++;
        used++;
        printf("%c", name[flow][0]);
    }
    printf("\n\nFlow   served  avg delay  max delay  still queued\n");
    for (int i = 0; i < FLOWS; i++)
        printf("%-6s %6d  %9.2f  %9d  %12d\n", name[i], served[i],
               served[i] ? (double)total_delay[i] / served[i] : 0.0, max_delay[i], tail[i] - head[i]);
    return 0;
}
