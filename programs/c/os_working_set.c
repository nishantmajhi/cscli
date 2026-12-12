/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Working set model and locality of reference
 * The working set W(t, delta) is the set of distinct pages referenced in the
 * last delta references. Its size shows how locality changes over time and
 * how many frames a process needs to avoid thrashing.
 * Build: gcc -Wall -Wextra -std=c11 os_working_set.c -o os_working_set
 * Run:   ./os_working_set
 */
#include <stdio.h>

#define DELTA 5

int main(void) {
    /* two phases of locality: pages {1,2,3} then pages {6,7} */
    int ref[] = {1, 2, 1, 3, 2, 1, 2, 3, 6, 7, 7, 6, 6, 7, 7, 6, 1, 2};
    int n = sizeof ref / sizeof ref[0];

    printf("Window delta = %d references\n\n t  ref  working set          |W|\n", DELTA);
    for (int t = 0; t < n; t++) {
        int seen[16] = {0}, size = 0;
        int from = t - DELTA + 1 < 0 ? 0 : t - DELTA + 1;
        printf("%2d  %3d  {", t, ref[t]);
        for (int k = from; k <= t; k++)
            if (!seen[ref[k]]) {
                seen[ref[k]] = 1;
                printf("%s%d", size ? "," : "", ref[k]);
                size++;
            }
        printf("}%*s %d\n", 18 - 2 * size, "", size);
    }
    printf("\nThe working set shrinks/grows as the program moves between localities.\n");
    return 0;
}
