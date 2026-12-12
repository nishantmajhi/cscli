/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Framing: bit stuffing (HDLC)
 * Frames are delimited by the flag 01111110. The sender inserts a 0 after
 * every five consecutive 1s in the data so the flag never appears inside;
 * the receiver removes those stuffed 0s.
 * Build: gcc -Wall -Wextra -std=c11 cn_bit_stuffing.c -o cn_bit_stuffing
 * Run:   ./cn_bit_stuffing [bit-string]   (default 01111110111110011111100)
 */
#include <stdio.h>
#include <string.h>

#define FLAG "01111110"

static void stuff(const char *in, char *out) {
    int ones = 0;
    for (; *in; in++) {
        *out++ = *in;
        ones = *in == '1' ? ones + 1 : 0;
        if (ones == 5) { *out++ = '0'; ones = 0; }   /* stuffed bit */
    }
    *out = '\0';
}

static void destuff(const char *in, char *out) {
    int ones = 0;
    for (; *in; in++) {
        if (ones == 5) { ones = 0; continue; }       /* skip the stuffed 0 */
        *out++ = *in;
        ones = *in == '1' ? ones + 1 : 0;
    }
    *out = '\0';
}

int main(int argc, char *argv[]) {
    const char *data = argc > 1 ? argv[1] : "01111110111110011111100";
    if (strlen(data) > 200) return 1;
    char stuffed[512], frame[600], payload[512], recovered[512];

    stuff(data, stuffed);
    snprintf(frame, sizeof frame, "%s%s%s", FLAG, stuffed, FLAG);
    printf("Original data : %s\n", data);
    printf("After stuffing: %s\n", stuffed);
    printf("Frame on wire : %s\n", frame);

    /* receiver strips the flags and removes stuffed bits */
    size_t fl = strlen(FLAG), len = strlen(frame);
    snprintf(payload, sizeof payload, "%.*s", (int)(len - 2 * fl), frame + fl);
    destuff(payload, recovered);
    printf("Destuffed     : %s\n", recovered);
    printf("Match original: %s\n", strcmp(recovered, data) == 0 ? "yes" : "no");
    return 0;
}
