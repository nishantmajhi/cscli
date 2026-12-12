/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Segmentation
 * A logical address is (segment, offset). The segment table gives base and
 * limit; offsets beyond the limit cause a segmentation fault trap.
 * Build: gcc -Wall -Wextra -std=c11 os_segmentation_address_translation.c -o os_segmentation_address_translation
 * Run:   ./os_segmentation_address_translation
 */
#include <stdio.h>

struct seg { const char *name; int base, limit; };

int main(void) {
    struct seg table[] = {
        {"code", 1400, 1000}, {"data", 6300, 400}, {"stack", 4300, 400},
        {"heap", 3200, 1100}, {"lib", 4700, 1000}};
    int nseg = sizeof table / sizeof table[0];
    int addr[][2] = {{0, 430}, {1, 10}, {2, 500}, {3, 400}, {4, 112}, {5, 10}};
    int n = sizeof addr / sizeof addr[0];

    printf("Segment table:\nSeg  Name   Base  Limit\n");
    for (int i = 0; i < nseg; i++)
        printf("%3d  %-5s %5d  %5d\n", i, table[i].name, table[i].base, table[i].limit);

    printf("\n(Seg, Offset)  Physical\n");
    for (int i = 0; i < n; i++) {
        int s = addr[i][0], d = addr[i][1];
        printf("(%d, %4d)      ", s, d);
        if (s >= nseg) printf("TRAP: invalid segment number\n");
        else if (d >= table[s].limit) printf("TRAP: offset exceeds limit %d\n", table[s].limit);
        else printf("%d\n", table[s].base + d);   /* physical = base + offset */
    }
    return 0;
}
