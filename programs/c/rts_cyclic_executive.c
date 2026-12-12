/* Course: CSC485 Real Time Systems
 * Unit 3: Clock-driven scheduling - cyclic executive
 * Chooses a frame size f satisfying Liu's three constraints
 *   (1) f >= max e_i   (2) f divides the hyperperiod H
 *   (3) 2f - gcd(p_i, f) <= D_i for every task,
 * builds a static schedule table frame by frame (earliest deadline first
 * among released jobs that fit), and then "executes" the major cycle as a
 * table-driven cyclic executive would.
 * Build: gcc -Wall -Wextra -std=c11 rts_cyclic_executive.c -o rts_cyclic_executive
 * Run:   ./rts_cyclic_executive
 */
#include <stdio.h>

#define N 3
#define MAXF 64

struct task { const char *name; int period, exec, deadline; };

static int gcd(int a, int b) { return b ? gcd(b, a % b) : a; }

int main(void) {
    struct task t[N] = {{"T1", 4, 1, 4}, {"T2", 5, 2, 5}, {"T3", 20, 2, 20}};
    int H = 1, emax = 0;
    for (int i = 0; i < N; i++) {
        H = H / gcd(H, t[i].period) * t[i].period;
        if (t[i].exec > emax) emax = t[i].exec;
    }
    printf("Tasks (p, e, D): T1(4,1,4) T2(5,2,5) T3(20,2,20); hyperperiod H = %d\n\n", H);

    int f = 0;
    printf("Candidate frame sizes:\n");
    for (int c = 1; c <= H; c++) {
        if (H % c != 0) continue;                       /* constraint 2 */
        int ok1 = c >= emax, ok3 = 1;                   /* constraint 1 */
        for (int i = 0; i < N; i++)
            if (2 * c - gcd(t[i].period, c) > t[i].deadline) ok3 = 0;   /* constraint 3 */
        printf("  f=%2d  f>=emax:%s  2f-gcd(p,f)<=D:%s\n", c, ok1 ? "yes" : "no ", ok3 ? "yes" : "no");
        if (ok1 && ok3 && c > f) f = c;                 /* prefer the largest valid frame */
    }
    if (!f) { printf("No valid frame size: split jobs into slices.\n"); return 1; }
    int frames = H / f;
    printf("Chosen frame size f = %d -> %d frames per major cycle\n\n", f, frames);

    /* build the table: in each frame, run released jobs (EDF order) that fit */
    int remaining[N][MAXF] = {{0}};   /* remaining work of job k of task i */
    int table[MAXF][8], count[MAXF] = {0};
    for (int i = 0; i < N; i++)
        for (int k = 0; k * t[i].period < H; k++) remaining[i][k] = t[i].exec;

    for (int fr = 0; fr < frames; fr++) {
        int start = fr * f, slack = f;
        for (;;) {
            int bi = -1, bk = -1, bd = 1 << 30;
            for (int i = 0; i < N; i++)
                for (int k = 0; k * t[i].period < H; k++) {
                    int rel = k * t[i].period, dl = rel + t[i].deadline;
                    /* job must be released by the frame start, finish by its deadline, and fit */
                    if (remaining[i][k] && rel <= start && dl >= start + f &&
                        remaining[i][k] <= slack && dl < bd) { bi = i; bk = k; bd = dl; }
                }
            if (bi < 0) break;
            slack -= remaining[bi][bk];
            remaining[bi][bk] = 0;
            table[fr][count[fr]++] = bi * 100 + bk;
        }
    }
    int unscheduled = 0;
    for (int i = 0; i < N; i++)
        for (int k = 0; k * t[i].period < H; k++) unscheduled += remaining[i][k] > 0;

    printf("Schedule table\nFrame  Time     Jobs\n");
    for (int fr = 0; fr < frames; fr++) {
        printf("%5d  %2d-%-2d   ", fr, fr * f, (fr + 1) * f);
        for (int j = 0; j < count[fr]; j++)
            printf("J%d,%d ", table[fr][j] / 100 + 1, table[fr][j] % 100 + 1);
        printf("\n");
    }
    printf(unscheduled ? "\n%d jobs could not be placed!\n" : "\nAll jobs placed (%d left over).\n", unscheduled);

    /* the cyclic executive itself: at each frame interrupt, run that frame's list */
    printf("\nCyclic executive, one major cycle:\n");
    for (int fr = 0; fr < frames; fr++) {
        printf("  [clock interrupt t=%2d] frame %d:", fr * f, fr);
        for (int j = 0; j < count[fr]; j++) printf(" call %s()", t[table[fr][j] / 100].name);
        printf("%s\n", count[fr] ? "" : " (idle / run aperiodic jobs in slack)");
    }
    return 0;
}
