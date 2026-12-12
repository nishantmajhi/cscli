/* Course: CSC376 Compiler Design and Construction
 * Unit 4.2: Code generator - a simple code generation algorithm with getReg
 * Translates a basic block of three-address statements (x = y op z, x = y)
 * into register-machine code (LD, ST, ADD, SUB, MUL, DIV). Register
 * descriptors record which names each register holds; a "dirty" flag
 * records that memory is out of date. getReg reuses registers, prefers free
 * ones, and spills only when necessary. Temporaries (t, u, v) are dead at
 * the end of the block; a, b, c, d are live and are stored back.
 * Build: gcc -Wall -std=c11 cd_simple_code_generator.c -o codegen
 * Run:   ./codegen
 */
#include <stdio.h>
#include <string.h>

#define NREG 3
#define MAXV 8
static const char *block[][4] = {         /* x = y op z  (op "" means copy x = y) */
    { "t", "a", "-", "b" },
    { "u", "a", "-", "c" },
    { "v", "t", "+", "u" },
    { "a", "d", "",  ""  },
    { "d", "v", "+", "u" },
};
#define N ((int)(sizeof block / sizeof block[0]))

static char reg[NREG][MAXV][4];           /* names held by each register */
static int nnames[NREG];
static int dirty(const char *v);
static char dirtyset[16][4]; static int ndirty = 0;

static int is_temp(const char *v) { return strchr("tuv", v[0]) != NULL; }
/* is v needed after statement i? (used later before being redefined, or live on exit) */
static int live_after(const char *v, int i) {
    for (int k = i + 1; k < N; k++) {
        if (!strcmp(block[k][1], v) || !strcmp(block[k][3], v)) return 1;
        if (!strcmp(block[k][0], v)) return 0;
    }
    return !is_temp(v);
}
static int holds(int r, const char *v) { for (int k = 0; k < nnames[r]; k++) if (!strcmp(reg[r][k], v)) return 1; return 0; }
static int where(const char *v) { for (int r = 0; r < NREG; r++) if (holds(r, v)) return r; return -1; }
static void remove_name(const char *v) {
    for (int r = 0; r < NREG; r++)
        for (int k = 0; k < nnames[r]; k++)
            if (!strcmp(reg[r][k], v)) { strcpy(reg[r][k], reg[r][--nnames[r]]); k--; }
}
static int dirty(const char *v) { for (int k = 0; k < ndirty; k++) if (!strcmp(dirtyset[k], v)) return 1; return 0; }
static void set_dirty(const char *v, int d) {
    for (int k = 0; k < ndirty; k++) if (!strcmp(dirtyset[k], v)) { if (!d) strcpy(dirtyset[k], dirtyset[--ndirty]); return; }
    if (d) strcpy(dirtyset[ndirty++], v);
}

/* cost of emptying register r: number of stores needed */
static int spill_cost(int r, int i) {
    int c = 0;
    for (int k = 0; k < nnames[r]; k++)
        if (dirty(reg[r][k]) && live_after(reg[r][k], i - 1) && where(reg[r][k]) == r) c++;
    return c;
}
static int getreg(int i, int avoid1, int avoid2) {
    int best = -1, bestc = 1000;
    for (int r = 0; r < NREG; r++) {
        if (r == avoid1 || r == avoid2) continue;
        int c = nnames[r] == 0 ? -1 : spill_cost(r, i);
        if (c < bestc) { best = r; bestc = c; }
    }
    for (int k = 0; k < nnames[best]; k++) {
        const char *v = reg[best][k];
        if (dirty(v) && live_after(v, i - 1)) { printf("    ST %s, R%d          ; spill\n", v, best); set_dirty(v, 0); }
    }
    nnames[best] = 0;
    return best;
}
static int load(const char *v, int i, int avoid) {
    int r = where(v);
    if (r >= 0) return r;
    r = getreg(i, avoid, -1);
    printf("    LD R%d, %s\n", r, v);
    strcpy(reg[r][nnames[r]++], v);
    return r;
}
static const char *mnemonic(const char *op) {
    switch (op[0]) { case '+': return "ADD"; case '-': return "SUB"; case '*': return "MUL"; default: return "DIV"; }
}
static void show_desc(void) {
    printf("        ; ");
    for (int r = 0; r < NREG; r++) {
        printf("R%d={", r);
        for (int k = 0; k < nnames[r]; k++) printf(k ? ",%s" : "%s", reg[r][k]);
        printf("} ");
    }
    printf("\n");
}

int main(void) {
    printf("Three-address code:\n");
    for (int i = 0; i < N; i++) {
        if (block[i][2][0]) printf("  %s = %s %s %s\n", block[i][0], block[i][1], block[i][2], block[i][3]);
        else printf("  %s = %s\n", block[i][0], block[i][1]);
    }
    printf("\nTarget code with %d registers (register descriptors after each step):\n", NREG);
    for (int i = 0; i < N; i++) {
        const char *x = block[i][0], *y = block[i][1], *op = block[i][2], *z = block[i][3];
        printf("  %s = %s %s %s\n", x, y, op, z);
        if (!op[0]) {                                  /* copy: x joins y's register */
            int ry = load(y, i, -1);
            remove_name(x);
            strcpy(reg[ry][nnames[ry]++], x);
            set_dirty(x, 1);
        } else {
            int ry = load(y, i, -1);
            int rz = load(z, i, ry);
            int rx;
            /* reuse y's register if y holds nothing else needed afterwards */
            if (nnames[ry] == 1 && !live_after(y, i) && ry != rz) rx = ry;
            else if (nnames[rz] == 1 && !live_after(z, i) && rz != ry) rx = rz;
            else rx = getreg(i + 1, ry, rz);
            printf("    %s R%d, R%d, R%d\n", mnemonic(op), rx, ry, rz);
            remove_name(x);
            nnames[rx] = 0;
            strcpy(reg[rx][nnames[rx]++], x);
            set_dirty(x, 1);
        }
        show_desc();
    }
    printf("  ; end of block: store live variables whose memory copy is stale\n");
    for (int r = 0; r < NREG; r++)
        for (int k = 0; k < nnames[r]; k++)
            if (!is_temp(reg[r][k]) && dirty(reg[r][k])) { printf("    ST %s, R%d\n", reg[r][k], r); set_dirty(reg[r][k], 0); }
    return 0;
}
