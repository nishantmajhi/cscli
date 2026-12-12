/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Error detection: Cyclic Redundancy Check
 * Part 1: textbook CRC by modulo-2 (XOR) long division of a bit string by
 * a generator polynomial, showing the remainder appended by the sender and
 * the check at the receiver. Part 2: the CRC-32 used by Ethernet, computed
 * bit by bit.
 * Build: gcc -Wall -Wextra -std=c11 cn_crc.c -o cn_crc
 * Run:   ./cn_crc [data-bits] [generator-bits]   (default 1101011011 10011)
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>

/* returns remainder (length glen-1) of dividing bits by gen, modulo 2 */
static void mod2_div(const char *bits, const char *gen, char *rem) {
    size_t n = strlen(bits), g = strlen(gen);
    char work[256];
    strcpy(work, bits);
    for (size_t i = 0; i + g <= n; i++) {
        if (work[i] == '1')                       /* divide only when leading bit is 1 */
            for (size_t j = 0; j < g; j++)
                work[i + j] = work[i + j] == gen[j] ? '0' : '1';   /* XOR */
    }
    strcpy(rem, work + n - (g - 1));
}

static uint32_t crc32(const uint8_t *data, size_t len) {
    uint32_t crc = 0xFFFFFFFFu;
    for (size_t i = 0; i < len; i++) {
        crc ^= data[i];
        for (int k = 0; k < 8; k++)               /* reflected polynomial 0xEDB88320 */
            crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1u)));
    }
    return ~crc;
}

int main(int argc, char *argv[]) {
    const char *data = argc > 1 ? argv[1] : "1101011011";
    const char *gen = argc > 2 ? argv[2] : "10011";        /* x^4 + x + 1 */
    size_t g = strlen(gen);
    if (strlen(data) + g > 200) { printf("input too long\n"); return 1; }

    char padded[256], rem[64], codeword[256];
    snprintf(padded, sizeof padded, "%s%.*s", data, (int)(g - 1), "0000000000000000000000000000000");
    mod2_div(padded, gen, rem);
    snprintf(codeword, sizeof codeword, "%s%s", data, rem);

    printf("Data bits         : %s\n", data);
    printf("Generator         : %s (degree %zu)\n", gen, g - 1);
    printf("Data + %zu zeros    : %s\n", g - 1, padded);
    printf("Remainder (CRC)   : %s\n", rem);
    printf("Transmitted frame : %s\n", codeword);

    mod2_div(codeword, gen, rem);
    printf("Receiver remainder: %s -> %s\n", rem, strchr(rem, '1') ? "ERROR" : "no error");
    codeword[3] = codeword[3] == '0' ? '1' : '0';          /* corrupt one bit */
    mod2_div(codeword, gen, rem);
    printf("Corrupted frame   : %s\nReceiver remainder: %s -> %s\n", codeword, rem,
           strchr(rem, '1') ? "ERROR detected" : "no error");

    const char *text = "123456789";
    printf("\nCRC-32 (Ethernet) of \"%s\" = 0x%08X (standard check value 0xCBF43926)\n",
           text, crc32((const uint8_t *)text, strlen(text)));
    return 0;
}
