/* Course: CSC376 Compiler Design and Construction
 * Unit 3.2: Run-time storage management - activation records on a control stack
 * Simulates the run-time stack for a recursive program: each call pushes an
 * activation record holding return value, actual parameters, control link
 * (caller's frame), access link, saved return address and locals; each
 * return pops it. The stack is printed at the deepest point, and the
 * activation tree of the calls is shown.
 * Build: gcc -Wall -std=c11 cd_activation_records.c -o activation
 * Run:   ./activation [n]    (simulates fact(n) called from main, default 3)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char proc[8];
    int param, local, retval;
    int control_link;        /* index of caller's record */
    int access_link;         /* index of lexically enclosing record (main) */
    const char *return_addr;
} Record;

static Record stack[64];
static int top = -1, maxdepth = 0, depth = 0;

static void show_stack(const char *when) {
    printf("\nControl stack %s (top first):\n", when);
    for (int i = top; i >= 0; i--) {
        Record *r = &stack[i];
        printf("  +--------------------------------+\n");
        printf("  | [%d] %-6s                     |\n", i, r->proc);
        if (strcmp(r->proc, "main")) {
            char rv[16], cl[16], al[16];
            if (r->retval) snprintf(rv, sizeof rv, "%d", r->retval); else strcpy(rv, "? (not yet)");
            snprintf(cl, sizeof cl, "-> [%d]", r->control_link);
            snprintf(al, sizeof al, "-> [%d]", r->access_link);
            printf("  |  return value : %-14s |\n", rv);
            printf("  |  parameter n  : %-14d |\n", r->param);
            printf("  |  control link : %-14s |\n", cl);
            printf("  |  access link  : %-14s |\n", al);
            printf("  |  return addr  : %-14s |\n", r->return_addr);
            printf("  |  local tmp    : %-14d |\n", r->local);
        } else {
            printf("  |  local result : %-14d |\n", r->local);
        }
    }
    printf("  +--------------------------------+\n");
}

static void push(const char *proc, int param, const char *ret) {
    Record *r = &stack[++top];
    memset(r, 0, sizeof *r);
    snprintf(r->proc, sizeof r->proc, "%s", proc);
    r->param = param;
    r->control_link = top - 1;
    r->access_link = 0;                 /* fact is nested directly in main */
    r->return_addr = ret;
    printf("%*scall %s(%d): push record [%d]\n", depth * 2, "", proc, param, top);
}

static int fact(int n, const char *ret) {
    push("fact", n, ret);
    depth++;
    int result;
    if (n <= 1) {
        result = 1;
        if (depth > maxdepth) { maxdepth = depth; show_stack("at the deepest call"); printf("\n"); }
    } else {
        stack[top].local = n;
        result = n * fact(n - 1, "fact+L1");
    }
    stack[top].retval = result;
    depth--;
    printf("%*sreturn %d from fact(%d): pop record [%d], control link restores [%d]\n",
           depth * 2, "", result, n, top, stack[top].control_link);
    top--;
    return result;
}

static void tree(int n, int indent) {
    printf("%*sfact(%d)\n", indent, "", n);
    if (n > 1) tree(n - 1, indent + 4);
}

int main(int argc, char **argv) {
    int n = argc > 1 ? atoi(argv[1]) : 3;
    if (n < 1 || n > 12) { printf("n must be 1..12\n"); return 1; }
    push("main", 0, "OS");
    depth++;
    stack[0].local = fact(n, "main+L0");
    printf("\nmain: result = %d\n", stack[0].local);
    printf("\nActivation tree:\nmain\n");
    tree(n, 4);
    return 0;
}
