/* Course: CSC376 Compiler Design and Construction
 * Unit 2.3 and 3.1: Scoping - a chained symbol table for nested blocks
 * Each block gets its own table linked to the table of the enclosing block.
 * Lookup searches from the innermost scope outward, so inner declarations
 * hide outer ones (static/lexical scoping). Blocks are opened with '{' and
 * closed with '}' in a small token program.
 * Build: gcc -Wall -std=c11 cd_scoped_symbol_table.c -o scopes
 * Run:   ./scopes
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct Entry { char name[16], type[8]; struct Entry *next; } Entry;
typedef struct Env { Entry *entries; struct Env *prev; int level; } Env;

static Env *top = NULL;

static void open_scope(void) {
    Env *e = calloc(1, sizeof *e);
    e->prev = top;
    e->level = top ? top->level + 1 : 0;
    top = e;
    printf("%*s{  open scope level %d\n", top->level * 4, "", top->level);
}
static void close_scope(void) {
    printf("%*s}  close scope level %d (entries:", top->level * 4, "", top->level);
    for (Entry *x = top->entries; x; ) { Entry *n = x->next; printf(" %s", x->name); free(x); x = n; }
    printf(")\n");
    Env *p = top->prev;
    free(top);
    top = p;
}
static void declare(const char *type, const char *name) {
    for (Entry *x = top->entries; x; x = x->next)
        if (!strcmp(x->name, name)) { printf("%*s   error: %s redeclared in the same scope\n", top->level * 4, "", name); return; }
    Entry *x = calloc(1, sizeof *x);
    snprintf(x->name, sizeof x->name, "%s", name);
    snprintf(x->type, sizeof x->type, "%s", type);
    x->next = top->entries;
    top->entries = x;
    printf("%*s   declare %s %s\n", top->level * 4, "", type, name);
}
static void use(const char *name) {
    for (Env *e = top; e; e = e->prev)
        for (Entry *x = e->entries; x; x = x->next)
            if (!strcmp(x->name, name)) {
                printf("%*s   use %s -> %s declared at level %d\n", top->level * 4, "", name, x->type, e->level);
                return;
            }
    printf("%*s   use %s -> ERROR: undeclared\n", top->level * 4, "", name);
}

int main(void) {
    /* { int x; int y; { float x; use x; use y; { char y; use x; use y; } use y; } use x; use z; int x; } */
    const char *prog[] = { "{", "int x", "int y", "{", "float x", "use x", "use y", "{", "char y",
                           "use x", "use y", "}", "use y", "}", "use x", "use z", "int x", "}" };
    for (size_t i = 0; i < sizeof prog / sizeof *prog; i++) {
        char a[16], b[16];
        if (!strcmp(prog[i], "{")) open_scope();
        else if (!strcmp(prog[i], "}")) close_scope();
        else if (sscanf(prog[i], "%15s %15s", a, b) == 2) {
            if (!strcmp(a, "use")) use(b); else declare(a, b);
        }
    }
    return 0;
}
