/* Course: CSC115 C Programming
 * Unit 4: Operators and Expression - Evaluation of Expression,
 * Operator Precedence and Associativity
 * Evaluates expressions step by step to show which operator binds first.
 * Build: gcc -Wall -Wextra -std=c11 operator_precedence.c -o operator_precedence
 * Run:   ./operator_precedence        (no input)
 */
#include <stdio.h>

/* gcc warns about some expressions below because they rely on precedence
 * rules that readers often forget; here that is exactly the point. */
#pragma GCC diagnostic ignored "-Wparentheses"

int main(void) {
    int a = 10, b = 5, c = 2, d;

    /* * and / have higher precedence than + and - */
    d = a + b * c;              /* 10 + (5*2) = 20 */
    printf("a + b * c        = %d\n", d);
    d = (a + b) * c;            /* parentheses first: 15*2 = 30 */
    printf("(a + b) * c      = %d\n", d);

    /* Same precedence -> associativity decides. * / % are left to right */
    d = a / b * c;              /* (10/5)*2 = 4, not 10/(5*2)=1 */
    printf("a / b * c        = %d  (left to right)\n", d);

    /* Assignment is right to left */
    int x, y, z;
    x = y = z = 7;              /* z=7, then y=z, then x=y */
    printf("x = y = z = 7    -> x=%d y=%d z=%d (right to left)\n", x, y, z);

    /* Relational before logical, && before || */
    int r = a > b && b > c || c > a;   /* ((a>b) && (b>c)) || (c>a) */
    printf("a>b && b>c || c>a = %d\n", r);

    /* Unary minus and ! bind tighter than binary operators */
    printf("-a + b           = %d\n", -a + b);
    printf("!a + 1           = %d  (!a is 0)\n", !a + 1);

    /* Shift is lower than + */
    printf("1 << 2 + 1       = %d  (1 << 3)\n", 1 << 2 + 1);

    /* Integer vs floating evaluation */
    printf("7 / 2            = %d\n", 7 / 2);
    printf("7 / 2.0          = %.1f (operand promoted to double)\n", 7 / 2.0);
    printf("(float)7 / 2     = %.1f (explicit type cast)\n", (float)7 / 2);

    /* A longer textbook example */
    float result = 3 + 4 * 5 - 6 / 2 + 8 % 3;  /* 3 + 20 - 3 + 2 = 22 */
    printf("3 + 4*5 - 6/2 + 8%%3 = %.0f\n", result);
    return 0;
}
