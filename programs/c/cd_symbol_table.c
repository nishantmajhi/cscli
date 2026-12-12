/* Course: CSC376 Compiler Design and Construction
 * Unit 3.1: Symbol Table Design - hash table with chaining
 * Stores name, kind, type, size and offset (relative address) for each
 * identifier. Supports insert (detects redeclaration), lookup, modify and
 * delete, and prints the table with each bucket's chain. Uses the
 * hashpjw hash function from the dragon book.
 * Build: gcc -Wall -std=c11 cd_symbol_table.c -o symtab
 * Run:   ./symtab
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BUCKETS 11

typedef struct Symbol {
    char name[32], kind[12], type[12];
    int size, offset;
    struct Symbol *next;            /* next symbol in the same bucket */
} Symbol;

static Symbol *table[BUCKETS];
static int next_offset = 0;

static unsigned hashpjw(const char *s) {
    unsigned h = 0, g;
    for (; *s; s++) {
        h = (h << 4) + (unsigned char)*s;
        if ((g = h & 0xf0000000u) != 0) { h ^= g >> 24; h ^= g; }
    }
    return h % BUCKETS;
}
static int type_size(const char *t) {
    return !strcmp(t, "char") ? 1 : !strcmp(t, "double") ? 8 : 4;
}
static Symbol *lookup(const char *name) {
    for (Symbol *s = table[hashpjw(name)]; s; s = s->next)
        if (!strcmp(s->name, name)) return s;
    return NULL;
}
static Symbol *insert(const char *name, const char *kind, const char *type, int count) {
    if (lookup(name)) { printf("  error: '%s' already declared\n", name); return NULL; }
    Symbol *s = calloc(1, sizeof *s);
    snprintf(s->name, sizeof s->name, "%s", name);
    snprintf(s->kind, sizeof s->kind, "%s", kind);
    snprintf(s->type, sizeof s->type, "%s", type);
    s->size = strcmp(kind, "function") ? type_size(type) * count : 0;
    s->offset = strcmp(kind, "function") ? next_offset : -1;
    next_offset += s->size;
    unsigned h = hashpjw(name);
    s->next = table[h];                 /* insert at the head of the chain */
    table[h] = s;
    printf("  inserted %-8s in bucket %2u\n", name, h);
    return s;
}
static void delete(const char *name) {
    Symbol **p = &table[hashpjw(name)];
    for (; *p; p = &(*p)->next)
        if (!strcmp((*p)->name, name)) { Symbol *d = *p; *p = d->next; free(d); printf("  deleted %s\n", name); return; }
    printf("  delete: %s not found\n", name);
}
static void print_table(void) {
    printf("\n%-8s %-8s %-9s %-7s %-5s %s\n", "Bucket", "Name", "Kind", "Type", "Size", "Offset");
    for (int b = 0; b < BUCKETS; b++)
        for (Symbol *s = table[b]; s; s = s->next)
            printf("%-8d %-8s %-9s %-7s %-5d %d\n", b, s->name, s->kind, s->type, s->size, s->offset);
    printf("\n");
}

int main(void) {
    printf("Declarations: int count, i; float avg; char name[20]; double total; int main();\n");
    insert("count", "variable", "int", 1);
    insert("i", "variable", "int", 1);
    insert("avg", "variable", "float", 1);
    insert("name", "array", "char", 20);
    insert("total", "variable", "double", 1);
    insert("main", "function", "int", 0);
    insert("i", "variable", "float", 1);            /* redeclaration error */
    print_table();

    const char *queries[] = { "avg", "sum", "name" };
    for (int k = 0; k < 3; k++) {
        Symbol *s = lookup(queries[k]);
        if (s) printf("lookup(%s): %s %s, offset %d\n", queries[k], s->type, s->kind, s->offset);
        else printf("lookup(%s): not found (undeclared identifier)\n", queries[k]);
    }
    Symbol *s = lookup("avg");
    if (s) { strcpy(s->type, "double"); s->size = 8; printf("modified avg: type is now double\n"); }
    delete("count");
    delete("xyz");
    print_table();
    return 0;
}
