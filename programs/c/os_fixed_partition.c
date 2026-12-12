/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Multiprogramming with fixed partitions (MFT)
 * Memory is divided into equal fixed partitions; each process gets one
 * whole partition, causing internal fragmentation. Compare with variable
 * partitions (MVT), which have no internal but external fragmentation.
 * Build: gcc -Wall -Wextra -std=c11 os_fixed_partition.c -o os_fixed_partition
 * Run:   ./os_fixed_partition
 */
#include <stdio.h>

int main(void) {
    int memory = 1000, os_size = 200;
    int part_size = 200;
    int procs[] = {150, 200, 90, 250, 120};
    int n = sizeof procs / sizeof procs[0];

    int partitions = (memory - os_size) / part_size;
    int used = 0, internal = 0;

    printf("MFT: user memory %d KB split into %d partitions of %d KB\n\n",
           memory - os_size, partitions, part_size);
    printf("Process  Size  Partition  Internal fragmentation\n");
    for (int i = 0; i < n; i++) {
        if (procs[i] > part_size) {
            printf("P%-6d %5d  ---        too large for any partition\n", i + 1, procs[i]);
        } else if (used == partitions) {
            printf("P%-6d %5d  ---        no free partition (waits)\n", i + 1, procs[i]);
        } else {
            internal += part_size - procs[i];
            printf("P%-6d %5d  %-9d  %d\n", i + 1, procs[i], used, part_size - procs[i]);
            used++;
        }
    }
    printf("\nTotal internal fragmentation = %d KB\n", internal);

    /* MVT: give each process exactly what it needs, in order */
    int free_mem = memory - os_size;
    printf("\nMVT: partitions created on demand from %d KB\n", free_mem);
    for (int i = 0; i < n; i++) {
        if (procs[i] <= free_mem) {
            free_mem -= procs[i];
            printf("P%d allocated %d KB, remaining %d KB\n", i + 1, procs[i], free_mem);
        } else {
            printf("P%d (%d KB) cannot be allocated: only %d KB free\n", i + 1, procs[i], free_mem);
        }
    }
    return 0;
}
