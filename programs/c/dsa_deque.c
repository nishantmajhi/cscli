/* Course: CSC211 Data Structures and Algorithms
 * Unit 3.2: Queue Applications / variants - Double-Ended Queue (deque)
 * Circular-array deque with insert and delete at both front and rear;
 * used as a stack (one end) and as a queue (both ends), and to check
 * palindromes.
 * Build: gcc -Wall -Wextra -std=c11 dsa_deque.c -o dsa_deque
 * Run:   ./dsa_deque        (no input)
 */
#include <stdio.h>
#include <ctype.h>

#define MAX 32

typedef struct { int a[MAX]; int front, count; } Deque;

void init(Deque *d) { d->front = 0; d->count = 0; }
int empty(const Deque *d) { return d->count == 0; }
int rearIndex(const Deque *d) { return (d->front + d->count - 1) % MAX; }

int insertFront(Deque *d, int x) {
    if (d->count == MAX) return 0;
    d->front = (d->front - 1 + MAX) % MAX;     /* step back with wrap-around */
    d->a[d->front] = x;
    d->count++;
    return 1;
}
int insertRear(Deque *d, int x) {
    if (d->count == MAX) return 0;
    d->a[(d->front + d->count) % MAX] = x;
    d->count++;
    return 1;
}
int deleteFront(Deque *d) { int x = d->a[d->front]; d->front = (d->front + 1) % MAX; d->count--; return x; }
int deleteRear(Deque *d)  { int x = d->a[rearIndex(d)]; d->count--; return x; }

void show(const Deque *d) {
    printf("  deque: ");
    for (int i = 0; i < d->count; i++) printf("%d ", d->a[(d->front + i) % MAX]);
    printf("\n");
}

int isPalindrome(const char *s) {
    Deque d;
    init(&d);
    for (int i = 0; s[i]; i++)
        if (isalpha((unsigned char)s[i])) insertRear(&d, tolower((unsigned char)s[i]));
    while (d.count > 1)
        if (deleteFront(&d) != deleteRear(&d)) return 0;   /* compare both ends */
    return 1;
}

int main(void) {
    Deque d;
    init(&d);
    insertRear(&d, 10); insertRear(&d, 20); insertFront(&d, 5); insertFront(&d, 1);
    show(&d);
    printf("  deleteFront -> %d\n", deleteFront(&d));
    printf("  deleteRear  -> %d\n", deleteRear(&d));
    show(&d);
    while (!empty(&d)) deleteRear(&d);
    printf("  emptied: %s\n\n", empty(&d) ? "yes" : "no");

    const char *words[] = {"Madam", "Never odd or even", "deque"};
    for (int i = 0; i < 3; i++)
        printf("\"%s\" is %sa palindrome\n", words[i], isPalindrome(words[i]) ? "" : "not ");
    return 0;
}
