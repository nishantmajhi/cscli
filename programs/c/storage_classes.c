/* Course: CSC115 C Programming
 * Unit 7: Functions - Scope, Visibility and Lifetime of a Variable
 * The four storage classes: auto, register, static, extern.
 * Build: gcc -Wall -Wextra -std=c11 storage_classes.c -o storage_classes
 * Run:   ./storage_classes        (no input)
 */
#include <stdio.h>

int globalCount = 0;          /* external linkage: visible to all functions */

void counter(void) {
    auto int a = 0;           /* auto: default for locals, recreated each call */
    static int s = 0;         /* static: initialised once, keeps its value */
    a++;
    s++;
    globalCount++;
    printf("  auto a = %d, static s = %d, global = %d\n", a, s, globalCount);
}

void useExtern(void) {
    extern int laterDefined;  /* extern: declared here, defined below */
    printf("  extern laterDefined = %d\n", laterDefined);
}

int laterDefined = 99;

int main(void) {
    printf("Calling counter() three times:\n");
    for (int i = 0; i < 3; i++)
        counter();

    register int fast = 0;    /* register: hint to keep in a CPU register */
    for (register int i = 1; i <= 100; i++)
        fast += i;
    printf("register sum 1..100 = %d (cannot take &fast)\n", fast);

    useExtern();

    {   /* block scope: inner x hides outer x */
        int x = 1;
        {
            int x = 2;
            printf("inner block x = %d\n", x);
        }
        printf("outer block x = %d\n", x);
    }
    return 0;
}
