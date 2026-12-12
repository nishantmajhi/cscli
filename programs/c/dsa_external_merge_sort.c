/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.1: Internal and External Sort
 * External sorting for data that does not fit in memory: read the input
 * file in chunks (runs) that fit in a small buffer, sort each run in
 * memory, write it to a temporary file, then k-way merge the runs.
 * Build: gcc -Wall -Wextra -std=c11 dsa_external_merge_sort.c -o dsa_external_merge_sort
 * Run:   ./dsa_external_merge_sort    (creates and removes temp files in the current directory)
 */
#include <stdio.h>
#include <stdlib.h>

#define BUFFER 4          /* pretend memory holds only 4 numbers */
#define MAXRUNS 16

int cmp(const void *x, const void *y) { return *(const int *)x - *(const int *)y; }

int main(void) {
    int data[] = {29, 3, 77, 12, 54, 8, 91, 40, 17, 66, 5, 33, 80, 21};
    int n = sizeof data / sizeof data[0];

    FILE *in = fopen("ext_input.txt", "w");
    if (!in) { perror("ext_input.txt"); return 1; }
    for (int i = 0; i < n; i++) fprintf(in, "%d\n", data[i]);
    fclose(in);

    /* Phase 1: create sorted runs */
    in = fopen("ext_input.txt", "r");
    if (!in) return 1;
    int buf[BUFFER], runs = 0, k;
    char name[32];
    do {
        for (k = 0; k < BUFFER && fscanf(in, "%d", &buf[k]) == 1; k++) {}
        if (k == 0) break;
        qsort(buf, k, sizeof(int), cmp);              /* internal sort of one run */
        snprintf(name, sizeof name, "ext_run%d.txt", runs);
        FILE *r = fopen(name, "w");
        if (!r) return 1;
        printf("Run %d:", runs);
        for (int i = 0; i < k; i++) { fprintf(r, "%d\n", buf[i]); printf(" %d", buf[i]); }
        printf("\n");
        fclose(r);
        runs++;
    } while (k == BUFFER && runs < MAXRUNS);
    fclose(in);

    /* Phase 2: k-way merge, keeping only the current head of each run in memory */
    FILE *rf[MAXRUNS];
    int head[MAXRUNS], alive[MAXRUNS];
    for (int i = 0; i < runs; i++) {
        snprintf(name, sizeof name, "ext_run%d.txt", i);
        rf[i] = fopen(name, "r");
        alive[i] = rf[i] && fscanf(rf[i], "%d", &head[i]) == 1;
    }
    FILE *out = fopen("ext_output.txt", "w");
    if (!out) return 1;
    for (;;) {
        int best = -1;
        for (int i = 0; i < runs; i++)
            if (alive[i] && (best < 0 || head[i] < head[best])) best = i;
        if (best < 0) break;                          /* all runs exhausted */
        fprintf(out, "%d\n", head[best]);
        alive[best] = fscanf(rf[best], "%d", &head[best]) == 1;
    }
    fclose(out);
    for (int i = 0; i < runs; i++) {
        if (rf[i]) fclose(rf[i]);
        snprintf(name, sizeof name, "ext_run%d.txt", i);
        remove(name);
    }

    out = fopen("ext_output.txt", "r");
    if (!out) return 1;
    int x;
    printf("Merged output:");
    while (fscanf(out, "%d", &x) == 1) printf(" %d", x);
    printf("\n");
    fclose(out);
    remove("ext_input.txt");
    remove("ext_output.txt");
    return 0;
}
