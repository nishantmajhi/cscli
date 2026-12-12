/* Course: CSC211 Data Structures and Algorithms
 * Unit 1.2: Dynamic Memory Allocation in C
 * malloc, calloc, realloc and free used to build a resizable array of
 * structures; shows checking for NULL, avoiding leaks and dangling pointers.
 * Build: gcc -Wall -Wextra -std=c11 dsa_dynamic_memory_allocation.c -o dsa_dynamic_memory_allocation
 * Run:   ./dsa_dynamic_memory_allocation        (no input)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    int roll;
    char *name;          /* the name itself is also allocated dynamically */
} Student;

char *copyString(const char *s) {
    char *p = malloc(strlen(s) + 1);     /* +1 for the '\0' */
    if (p) strcpy(p, s);
    return p;
}

int main(void) {
    /* malloc: uninitialised block */
    int *a = malloc(5 * sizeof *a);
    if (a == NULL) { fprintf(stderr, "out of memory\n"); return 1; }
    for (int i = 0; i < 5; i++) a[i] = (i + 1) * 10;

    /* calloc: zero-initialised block */
    int *z = calloc(5, sizeof *z);
    if (z == NULL) { free(a); return 1; }
    printf("malloc'ed: ");
    for (int i = 0; i < 5; i++) printf("%d ", a[i]);
    printf("\ncalloc'ed: ");
    for (int i = 0; i < 5; i++) printf("%d ", z[i]);

    /* realloc: grow the block, old contents are kept */
    int *bigger = realloc(a, 8 * sizeof *a);
    if (bigger == NULL) { free(a); free(z); return 1; }  /* a is still valid on failure */
    a = bigger;
    for (int i = 5; i < 8; i++) a[i] = (i + 1) * 10;
    printf("\nrealloc'ed to 8: ");
    for (int i = 0; i < 8; i++) printf("%d ", a[i]);
    printf("\n\n");
    free(a);
    free(z);
    a = NULL;            /* avoid a dangling pointer */

    /* A dynamic array of structures that grows as records arrive */
    const char *names[] = {"Anil", "Binita", "Chandan", "Durga", "Eshan"};
    int capacity = 2, count = 0;
    Student *list = malloc(capacity * sizeof *list);
    if (list == NULL) return 1;
    for (int i = 0; i < 5; i++) {
        if (count == capacity) {
            capacity *= 2;
            Student *tmp = realloc(list, capacity * sizeof *list);
            if (tmp == NULL) break;
            list = tmp;
            printf("(capacity doubled to %d)\n", capacity);
        }
        list[count].roll = 101 + i;
        list[count].name = copyString(names[i]);
        count++;
    }
    for (int i = 0; i < count; i++) printf("Roll %d: %s\n", list[i].roll, list[i].name);

    for (int i = 0; i < count; i++) free(list[i].name);   /* free inner blocks first */
    free(list);
    printf("All memory released.\n");
    return 0;
}
