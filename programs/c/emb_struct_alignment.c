/* Course: CSC487 Embedded Systems Programming
 * Unit 5 / Unit 6: Use of memory, structure layout and handling unaligned data
 * Shows padding inserted to keep members aligned, how ordering members by
 * size shrinks a struct, packed structs for protocol headers, and portable
 * reading of an unaligned little-endian 32-bit value byte by byte (older
 * ARM cores fault or rotate data on unaligned word loads).
 * Build: gcc -Wall -Wextra -std=c11 emb_struct_alignment.c -o emb_struct_alignment
 * Run:   ./emb_struct_alignment
 */
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

struct badly_ordered { uint8_t a; uint32_t b; uint8_t c; uint16_t d; };
struct well_ordered  { uint32_t b; uint16_t d; uint8_t a; uint8_t c; };
struct __attribute__((packed)) packed_header { uint8_t type; uint32_t length; uint16_t crc; };

/* read a 32-bit little-endian value from ANY address */
static uint32_t read_le32(const uint8_t *p) {
    return (uint32_t)p[0] | (uint32_t)p[1] << 8 | (uint32_t)p[2] << 16 | (uint32_t)p[3] << 24;
}

int main(void) {
    printf("struct badly_ordered: size %zu (a@%zu b@%zu c@%zu d@%zu)\n", sizeof(struct badly_ordered),
           offsetof(struct badly_ordered, a), offsetof(struct badly_ordered, b),
           offsetof(struct badly_ordered, c), offsetof(struct badly_ordered, d));
    printf("struct well_ordered:  size %zu (b@%zu d@%zu a@%zu c@%zu)\n", sizeof(struct well_ordered),
           offsetof(struct well_ordered, b), offsetof(struct well_ordered, d),
           offsetof(struct well_ordered, a), offsetof(struct well_ordered, c));
    printf("struct packed_header: size %zu (no padding, but slow/unaligned access to length)\n",
           sizeof(struct packed_header));
    printf("1000 badly ordered records waste %zu bytes of RAM\n\n",
           1000 * (sizeof(struct badly_ordered) - sizeof(struct well_ordered)));

    /* a received frame: 1-byte type followed by a 4-byte length at offset 1 (unaligned) */
    uint8_t frame[8] = {0x02, 0x78, 0x56, 0x34, 0x12, 0xAA, 0xBB, 0x00};
    uint32_t len_bytes = read_le32(frame + 1);
    uint32_t len_memcpy;
    memcpy(&len_memcpy, frame + 1, 4);           /* also safe: compiler picks legal loads */
    printf("length via byte loads: 0x%08X\n", (unsigned)len_bytes);
    printf("length via memcpy:     0x%08X (equal only on a little-endian CPU)\n", (unsigned)len_memcpy);
    printf("*(uint32_t *)(frame + 1) would be an unaligned access: avoid it.\n");
    return 0;
}
