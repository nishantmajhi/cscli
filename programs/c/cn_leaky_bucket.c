/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Traffic shaping: Leaky Bucket
 * Bursty arrivals go into a bucket (queue) of fixed capacity; packets leave
 * at a constant output rate. Arrivals that do not fit are dropped.
 * Build: gcc -Wall -Wextra -std=c11 cn_leaky_bucket.c -o cn_leaky_bucket
 * Run:   ./cn_leaky_bucket
 */
#include <stdio.h>

int main(void) {
    int capacity = 10;            /* bucket size in packets */
    int rate = 3;                 /* packets sent per tick */
    int arrivals[] = {5, 8, 0, 2, 12, 0, 0, 4, 0, 0};
    int ticks = sizeof arrivals / sizeof arrivals[0];
    int bucket = 0, dropped_total = 0;

    printf("Capacity = %d packets, output rate = %d packets/tick\n\n", capacity, rate);
    printf("Tick  Arrive  Accepted  Dropped  Sent  In bucket\n");
    for (int t = 0; t < ticks || bucket > 0; t++) {
        int in = t < ticks ? arrivals[t] : 0;
        int space = capacity - bucket;
        int accepted = in < space ? in : space;
        int dropped = in - accepted;
        bucket += accepted;
        int sent = bucket < rate ? bucket : rate;   /* constant leak */
        bucket -= sent;
        dropped_total += dropped;
        printf("%4d  %6d  %8d  %7d  %4d  %9d\n", t + 1, in, accepted, dropped, sent, bucket);
    }
    printf("\nTotal dropped = %d\n", dropped_total);
    return 0;
}
