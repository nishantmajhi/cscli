/* Course: CSC264 Operating Systems
 * Unit 4: Memory Management - Memory management with linked lists
 * Memory is a list of segments, each either a process (P) or a hole (H),
 * sorted by address. Allocation splits a hole (first fit); freeing merges
 * the released segment with neighbouring holes.
 * Build: gcc -Wall -Wextra -std=c11 os_memory_linked_list.c -o os_memory_linked_list
 * Run:   ./os_memory_linked_list
 */
#include <stdio.h>
#include <stdlib.h>

struct segment {
    char kind;              /* 'P' = process, 'H' = hole */
    int pid, start, length;
    struct segment *next;
};

static struct segment *head;

static struct segment *new_seg(char kind, int pid, int start, int len, struct segment *next) {
    struct segment *s = malloc(sizeof *s);
    if (!s) { perror("malloc"); exit(1); }
    s->kind = kind; s->pid = pid; s->start = start; s->length = len; s->next = next;
    return s;
}

static void show(void) {
    for (struct segment *s = head; s; s = s->next) {
        if (s->kind == 'P') printf("[P%d %d-%d] ", s->pid, s->start, s->start + s->length - 1);
        else printf("[H %d-%d] ", s->start, s->start + s->length - 1);
    }
    printf("\n");
}

static int allocate(int pid, int len) {
    for (struct segment *s = head; s; s = s->next) {
        if (s->kind == 'H' && s->length >= len) {
            if (s->length > len)   /* split: remainder stays a hole */
                s->next = new_seg('H', 0, s->start + len, s->length - len, s->next);
            s->kind = 'P'; s->pid = pid; s->length = len;
            return s->start;
        }
    }
    return -1;
}

static void release(int pid) {
    struct segment *prev = NULL;
    for (struct segment *s = head; s; prev = s, s = s->next) {
        if (s->kind != 'P' || s->pid != pid) continue;
        s->kind = 'H';
        /* merge with the following hole */
        if (s->next && s->next->kind == 'H') {
            struct segment *n = s->next;
            s->length += n->length;
            s->next = n->next;
            free(n);
        }
        /* merge with the preceding hole */
        if (prev && prev->kind == 'H') {
            prev->length += s->length;
            prev->next = s->next;
            free(s);
        }
        return;
    }
}

int main(void) {
    head = new_seg('H', 0, 0, 100, NULL);  /* 100 KB of free memory */
    show();
    printf("Allocate P1 (20) at %d\n", allocate(1, 20));
    printf("Allocate P2 (30) at %d\n", allocate(2, 30));
    printf("Allocate P3 (25) at %d\n", allocate(3, 25));
    show();
    printf("Release P2\n");  release(2); show();
    printf("Allocate P4 (10) at %d\n", allocate(4, 10)); show();
    printf("Release P1 (merges with nothing on the left)\n"); release(1); show();
    printf("Release P4 (merges holes on both sides)\n"); release(4); show();
    printf("Allocate P5 (60) at %d\n", allocate(5, 60));
    show();
    while (head) { struct segment *n = head->next; free(head); head = n; }
    return 0;
}
