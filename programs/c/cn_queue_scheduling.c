/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Queuing techniques for scheduling
 * Packets from three flows are served by a router output link using
 * FIFO, strict Priority Queuing and Weighted Round Robin (weights 3:2:1).
 * Prints the transmission order for each discipline.
 * Build: gcc -Wall -Wextra -std=c11 cn_queue_scheduling.c -o cn_queue_scheduling
 * Run:   ./cn_queue_scheduling
 */
#include <stdio.h>

#define FLOWS 3

int main(void) {
    /* arrival order of packets: flow id; flow 0 = voice (high), 2 = bulk (low) */
    int arrivals[] = {2, 2, 1, 0, 2, 1, 0, 2, 1, 0, 1, 0};
    int n = sizeof arrivals / sizeof arrivals[0];
    const char *fname[FLOWS] = {"voice", "video", "bulk"};

    printf("FIFO (arrival order):\n  ");
    int seq[FLOWS] = {0};
    for (int i = 0; i < n; i++) printf("%c%d ", 'A' + arrivals[i], ++seq[arrivals[i]]);

    /* build per-flow queues (packets numbered in arrival order per flow) */
    int count[FLOWS] = {0};
    for (int i = 0; i < n; i++) count[arrivals[i]]++;

    printf("\n\nStrict priority (all queued at once; voice > video > bulk):\n  ");
    for (int f = 0; f < FLOWS; f++)
        for (int k = 1; k <= count[f]; k++) printf("%c%d ", 'A' + f, k);

    printf("\n\nWeighted round robin (weights 3:2:1):\n  ");
    int weight[FLOWS] = {3, 2, 1}, sent[FLOWS] = {0}, left = n;
    while (left > 0)
        for (int f = 0; f < FLOWS; f++)
            for (int w = 0; w < weight[f] && sent[f] < count[f]; w++) {
                printf("%c%d ", 'A' + f, ++sent[f]);
                left--;
            }
    printf("\n\nKey: ");
    for (int f = 0; f < FLOWS; f++) printf("%c = %s  ", 'A' + f, fname[f]);
    printf("\n");
    return 0;
}
