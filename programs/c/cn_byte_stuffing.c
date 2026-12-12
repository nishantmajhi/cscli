/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Framing: byte (character) stuffing
 * Frames start and end with a FLAG byte. If FLAG or ESC occurs in the data,
 * the sender puts an ESC before it; the receiver drops each ESC and keeps
 * the next byte literally. Characters F and E are used for readability.
 * Build: gcc -Wall -Wextra -std=c11 cn_byte_stuffing.c -o cn_byte_stuffing
 * Run:   ./cn_byte_stuffing [text]   (default "ABFCDEEG")
 */
#include <stdio.h>
#include <string.h>

#define FLAG 'F'
#define ESC 'E'

int main(int argc, char *argv[]) {
    const char *data = argc > 1 ? argv[1] : "ABFCDEEG";
    if (strlen(data) > 200) return 1;
    char frame[512], out[512];
    int k = 0;

    frame[k++] = FLAG;                         /* start flag */
    for (const char *p = data; *p; p++) {
        if (*p == FLAG || *p == ESC) frame[k++] = ESC;   /* escape special bytes */
        frame[k++] = *p;
    }
    frame[k++] = FLAG;                         /* end flag */
    frame[k] = '\0';

    printf("FLAG = '%c', ESC = '%c'\n", FLAG, ESC);
    printf("Data         : %s\n", data);
    printf("Stuffed frame: %s\n", frame);

    /* receiver */
    int j = 0;
    for (int i = 1; i < k - 1; i++) {          /* skip the two flags */
        if (frame[i] == ESC) i++;              /* take the next byte literally */
        out[j++] = frame[i];
    }
    out[j] = '\0';
    printf("Unstuffed    : %s (%s)\n", out, strcmp(out, data) == 0 ? "matches" : "differs");
    return 0;
}
