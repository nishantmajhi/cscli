/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Error detection: Internet checksum (RFC 1071)
 * The sender sums 16-bit words with end-around carry (one's complement
 * addition) and sends the complement. The receiver sums data + checksum;
 * the result 0xFFFF (complement 0) means no error detected.
 * Build: gcc -Wall -Wextra -std=c11 cn_internet_checksum.c -o cn_internet_checksum
 * Run:   ./cn_internet_checksum
 */
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

static uint16_t checksum(const uint8_t *data, size_t len) {
    uint32_t sum = 0;
    for (size_t i = 0; i + 1 < len; i += 2)
        sum += (uint32_t)(data[i] << 8 | data[i + 1]);   /* 16-bit words, big endian */
    if (len % 2)
        sum += (uint32_t)data[len - 1] << 8;             /* pad the odd byte */
    while (sum >> 16)
        sum = (sum & 0xFFFF) + (sum >> 16);              /* fold the carries back in */
    return (uint16_t)~sum;
}

int main(void) {
    uint8_t msg[64] = "Computer Networks";
    size_t len = strlen((char *)msg);

    uint16_t cs = checksum(msg, len);
    printf("Data: \"%s\" (%zu bytes)\n", (char *)msg, len);
    printf("Sender checksum = 0x%04X\n", cs);

    /* receiver: append the checksum (on an even boundary) and verify */
    uint8_t frame[66];
    memcpy(frame, msg, len);
    size_t flen = len;
    if (flen % 2) frame[flen++] = 0;                     /* same padding as sender */
    frame[flen++] = (uint8_t)(cs >> 8);
    frame[flen++] = (uint8_t)(cs & 0xFF);
    printf("Receiver check over data+checksum = 0x%04X -> %s\n", checksum(frame, flen),
           checksum(frame, flen) == 0 ? "no error detected" : "ERROR");

    frame[3] ^= 0x04;                                    /* flip one bit in transit */
    printf("After flipping one bit             = 0x%04X -> %s\n", checksum(frame, flen),
           checksum(frame, flen) == 0 ? "no error detected" : "ERROR detected");

    /* the classic textbook example with four 16-bit words */
    uint8_t words[] = {0x45, 0x00, 0x00, 0x1c, 0x00, 0x01, 0x00, 0x00};
    printf("\nWords 4500 001C 0001 0000 -> checksum 0x%04X\n", checksum(words, sizeof words));
    return 0;
}
