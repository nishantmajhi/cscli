/* Course: CSC263 Computer Networks
 * Unit 5: Transport Layer - Traffic shaping: Token Bucket
 * Tokens are added at rate r up to capacity b; a packet may leave only by
 * spending one token. Unlike the leaky bucket, saved tokens allow short
 * bursts up to b packets while the long-term rate stays r.
 * Build: gcc -Wall -Wextra -std=c11 cn_token_bucket.c -o cn_token_bucket
 * Run:   ./cn_token_bucket
 */
#include <stdio.h>

int main(void) {
    int b = 6;                    /* bucket capacity (tokens) */
    int r = 2;                    /* tokens added per tick */
    int arrivals[] = {0, 0, 0, 9, 1, 0, 5, 0, 0, 0};
    int ticks = sizeof arrivals / sizeof arrivals[0];
    int tokens = b, queue = 0;    /* start with a full bucket */

    printf("Bucket = %d tokens, token rate = %d/tick\n\n", b, r);
    printf("Tick  Arrive  Tokens(before)  Sent  Queued  Tokens(after)\n");
    for (int t = 0; t < ticks; t++) {
        tokens += r;
        if (tokens > b) tokens = b;           /* extra tokens are discarded */
        queue += arrivals[t];
        int before = tokens;
        int sent = queue < tokens ? queue : tokens;
        queue -= sent;
        tokens -= sent;
        printf("%4d  %6d  %14d  %4d  %6d  %13d\n", t + 1, arrivals[t], before, sent, queue, tokens);
    }
    printf("\nBurst at tick 4: up to %d packets left at once, then output fell to %d/tick.\n", b, r);
    return 0;
}
