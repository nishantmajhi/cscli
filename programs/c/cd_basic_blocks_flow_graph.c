/* Course: CSC376 Compiler Design and Construction
 * Unit 4.2: Basic blocks and flow graphs
 * Finds leaders in a three-address program (first instruction, every jump
 * target, every instruction after a jump), partitions it into basic
 * blocks and prints the flow graph edges (fall-through and jump edges).
 * The program is the dragon book code that sets a 10x10 matrix to identity.
 * Build: gcc -Wall -std=c11 cd_basic_blocks_flow_graph.c -o blocks
 * Run:   ./blocks
 */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

static const char *code[] = {
    "i = 1",                  /* 1 */
    "j = 1",                  /* 2 */
    "t1 = 10 * i",            /* 3 */
    "t2 = t1 + j",            /* 4 */
    "t3 = 8 * t2",            /* 5 */
    "t4 = t3 - 88",           /* 6 */
    "a[t4] = 0.0",            /* 7 */
    "j = j + 1",              /* 8 */
    "if j <= 10 goto 3",      /* 9 */
    "i = i + 1",              /* 10 */
    "if i <= 10 goto 2",      /* 11 */
    "i = 1",                  /* 12 */
    "t5 = i - 1",             /* 13 */
    "t6 = 88 * t5",           /* 14 */
    "a[t6] = 1.0",            /* 15 */
    "i = i + 1",              /* 16 */
    "if i <= 10 goto 13",     /* 17 */
};
#define N ((int)(sizeof code / sizeof code[0]))

static int jump_target(const char *s) {       /* returns target or 0 */
    const char *g = strstr(s, "goto ");
    return g ? atoi(g + 5) : 0;
}
static int is_conditional(const char *s) { return strncmp(s, "if ", 3) == 0; }

int main(void) {
    int leader[N + 2] = { 0 };
    leader[1] = 1;                             /* rule 1: first instruction */
    for (int i = 1; i <= N; i++) {
        int t = jump_target(code[i - 1]);
        if (t) {
            leader[t] = 1;                     /* rule 2: target of a jump */
            if (i + 1 <= N) leader[i + 1] = 1; /* rule 3: instruction after a jump */
        }
    }
    int block_of[N + 2], start[N + 2], end[N + 2], nb = 0;
    for (int i = 1; i <= N; i++) {
        if (leader[i]) { start[++nb] = i; }
        block_of[i] = nb;
        end[nb] = i;
    }
    printf("Leaders:");
    for (int i = 1; i <= N; i++) if (leader[i]) printf(" %d", i);
    printf("\n\n");
    for (int b = 1; b <= nb; b++) {
        printf("B%d:\n", b);
        for (int i = start[b]; i <= end[b]; i++) printf("  %2d) %s\n", i, code[i - 1]);
    }
    printf("\nFlow graph edges:\n  ENTRY -> B1\n");
    for (int b = 1; b <= nb; b++) {
        const char *last = code[end[b] - 1];
        int t = jump_target(last);
        if (t) printf("  B%d -> B%d   (jump to %d)\n", b, block_of[t], t);
        if (!t || is_conditional(last)) {
            if (b < nb) printf("  B%d -> B%d   (fall through)\n", b, b + 1);
            else printf("  B%d -> EXIT\n", b);
        }
    }
    printf("\nLoops (back edges, target block <= source block):\n");
    for (int b = 1; b <= nb; b++) {
        int t = jump_target(code[end[b] - 1]);
        if (t && block_of[t] <= b) printf("  B%d -> B%d\n", b, block_of[t]);
    }
    return 0;
}
