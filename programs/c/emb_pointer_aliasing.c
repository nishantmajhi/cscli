/* Course: CSC487 Embedded Systems Programming
 * Unit 5: Efficient C Programming for ARM - pointer aliasing
 * If two pointers might point to the same memory (alias), the compiler must
 * reload values after every store through either pointer. Copying a value
 * into a local variable, or promising no aliasing with C99 "restrict",
 * lets it keep the value in a register. The program also shows that the
 * results really differ when the pointers DO alias.
 * Build: gcc -Wall -Wextra -std=c11 -O2 emb_pointer_aliasing.c -o emb_pointer_aliasing
 *        (compare the assembly with: gcc -O2 -S emb_pointer_aliasing.c)
 * Run:   ./emb_pointer_aliasing
 */
#include <stdio.h>

/* *step may alias timer1 or timer2, so it is loaded twice */
void timers_v1(int *timer1, int *timer2, int *step) {
    *timer1 += *step;
    *timer2 += *step;      /* compiler must reload *step: the store above may have changed it */
}

/* local copy: one load, kept in a register */
void timers_v2(int *timer1, int *timer2, int *step) {
    int s = *step;
    *timer1 += s;
    *timer2 += s;
}

/* restrict: the programmer promises the pointers do not overlap */
void timers_v3(int *restrict timer1, int *restrict timer2, const int *restrict step) {
    *timer1 += *step;
    *timer2 += *step;
}

int main(void) {
    int t1 = 10, t2 = 20, step = 5;
    timers_v1(&t1, &t2, &step);
    printf("no aliasing:   v1 -> t1=%d t2=%d\n", t1, t2);
    t1 = 10; t2 = 20;
    timers_v2(&t1, &t2, &step);
    printf("no aliasing:   v2 -> t1=%d t2=%d (same result, fewer loads)\n", t1, t2);

    /* now let step BE timer1 */
    int a = 10, b = 20;
    timers_v1(&a, &b, &a);
    printf("aliasing:      v1 -> timer1=%d timer2=%d (timer2 got the NEW value 20)\n", a, b);
    a = 10; b = 20;
    timers_v2(&a, &b, &a);
    printf("aliasing:      v2 -> timer1=%d timer2=%d (timer2 got the OLD value 10)\n", a, b);
    printf("calling timers_v3 with aliased pointers would be undefined behaviour.\n");
    return 0;
}
