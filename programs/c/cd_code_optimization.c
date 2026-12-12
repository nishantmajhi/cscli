/* Course: CSC376 Compiler Design and Construction
 * Unit 4.3: Code Optimization - basic optimization techniques on a basic block
 * Applies, pass by pass, to three-address code:
 *   1. constant folding and constant propagation,
 *   2. algebraic simplification and strength reduction (x*2 -> x+x, x*1 -> x, x+0 -> x),
 *   3. copy propagation,
 *   4. common subexpression elimination (a+8 and 8+a are the same),
 *   5. dead code elimination (temporaries never used afterwards).
 * Build: gcc -Wall -std=c11 cd_code_optimization.c -o optimize
 * Run:   ./optimize
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

typedef struct { char x[8], y[8], op[4], z[8]; int dead; } Instr;   /* x = y op z ; op "" = copy */
static Instr code[] = {
    { "t1", "4",  "*", "2"  },
    { "t2", "t1", "+", "a"  },
    { "t3", "b",  "*", "1"  },
    { "t4", "t3", "",  ""   },
    { "t5", "t4", "*", "2"  },
    { "t6", "t2", "+", "0"  },
    { "t7", "a",  "+", "8"  },
    { "t8", "c",  "-", "c"  },
    { "x",  "t6", "+", "t5" },
    { "y",  "t7", "*", "t2" },
};
#define N ((int)(sizeof code / sizeof code[0]))
static const char *live_out[] = { "x", "y", NULL };   /* variables used after the block */

static int isnum(const char *s) { if (*s == '-') s++; if (!*s) return 0; for (; *s; s++) if (!isdigit((unsigned char)*s)) return 0; return 1; }
static void print_code(const char *title) {
    printf("%s\n", title);
    for (int i = 0; i < N; i++) {
        if (code[i].dead) continue;
        if (code[i].op[0]) printf("    %s = %s %s %s\n", code[i].x, code[i].y, code[i].op, code[i].z);
        else printf("    %s = %s\n", code[i].x, code[i].y);
    }
    printf("\n");
}
static void make_copy(Instr *in, const char *v) { char t[8]; snprintf(t, 8, "%s", v); strcpy(in->y, t); in->op[0] = in->z[0] = 0; }
/* replace uses of name a by b in instructions after i (until a is redefined) */
static void propagate(int i, const char *a, const char *b) {
    for (int k = i + 1; k < N; k++) {
        if (code[k].dead) continue;
        if (!strcmp(code[k].y, a)) strcpy(code[k].y, b);
        if (!strcmp(code[k].z, a)) strcpy(code[k].z, b);
        if (!strcmp(code[k].x, a) || !strcmp(code[k].x, b)) break;
    }
}

int main(void) {
    print_code("Original block:");

    /* 1. constant folding + propagation */
    for (int i = 0; i < N; i++) {
        Instr *in = &code[i];
        if (in->op[0] && isnum(in->y) && isnum(in->z)) {
            long a = atol(in->y), b = atol(in->z), r = 0;
            switch (in->op[0]) { case '+': r = a + b; break; case '-': r = a - b; break; case '*': r = a * b; break; case '/': r = b ? a / b : 0; break; }
            char buf[8]; snprintf(buf, sizeof buf, "%ld", r);
            make_copy(in, buf);
        }
        if (!in->op[0] && isnum(in->y)) propagate(i, in->x, in->y);
    }
    print_code("After constant folding and constant propagation:");

    /* 2. algebraic identities and strength reduction */
    for (int i = 0; i < N; i++) {
        Instr *in = &code[i];
        if (!in->op[0]) continue;
        if ((in->op[0] == '*' && !strcmp(in->z, "1")) || ((in->op[0] == '+' || in->op[0] == '-') && !strcmp(in->z, "0"))) make_copy(in, in->y);
        else if (in->op[0] == '-' && !strcmp(in->y, in->z)) make_copy(in, "0");
        else if (in->op[0] == '*' && !strcmp(in->z, "2")) { strcpy(in->op, "+"); strcpy(in->z, in->y); }  /* cheaper add */
    }
    print_code("After algebraic simplification and strength reduction (x*2 => x+x):");

    /* 3. copy propagation: after x = y, use y for x */
    for (int i = 0; i < N; i++) if (!code[i].dead && !code[i].op[0]) propagate(i, code[i].x, code[i].y);
    print_code("After copy propagation:");

    /* 4. common subexpression elimination (no operand redefined in between) */
    for (int i = 0; i < N; i++) {
        if (code[i].dead || !code[i].op[0]) continue;
        for (int j = i + 1; j < N; j++) {
            if (!strcmp(code[j].x, code[i].y) || !strcmp(code[j].x, code[i].z) || !strcmp(code[j].x, code[i].x)) break;
            int same = !strcmp(code[j].y, code[i].y) && !strcmp(code[j].z, code[i].z);
            int swapped = (code[i].op[0] == '+' || code[i].op[0] == '*') &&      /* commutative */
                          !strcmp(code[j].y, code[i].z) && !strcmp(code[j].z, code[i].y);
            if (!code[j].dead && !strcmp(code[j].op, code[i].op) && (same || swapped)) {
                make_copy(&code[j], code[i].x);
                propagate(j, code[j].x, code[i].x);
            }
        }
    }
    print_code("After common subexpression elimination:");

    /* 5. dead code elimination: backwards, keep only names needed later */
    for (int changed = 1; changed;) {
        changed = 0;
        for (int i = N - 1; i >= 0; i--) {
            if (code[i].dead) continue;
            int used = 0;
            for (int k = 0; live_out[k]; k++) if (!strcmp(live_out[k], code[i].x)) used = 1;
            for (int k = i + 1; k < N && !used; k++)
                if (!code[k].dead && (!strcmp(code[k].y, code[i].x) || !strcmp(code[k].z, code[i].x))) used = 1;
            if (!used) { code[i].dead = 1; changed = 1; }
        }
    }
    print_code("After dead code elimination (final optimized block):");
    return 0;
}
