/* Course: CSC115 C Programming
 * Unit 4: Operators and Expression - Evaluation of Expression (type
 * conversion). Implicit promotion vs explicit casting, and truncation.
 * Build: gcc -Wall -Wextra -std=c11 type_conversion.c -o type_conversion
 * Run:   ./type_conversion        (no input)
 */
#include <stdio.h>

int main(void) {
    int i = 17, j = 5;
    float f = 2.5f;
    char ch = 'A';

    /* Implicit (automatic) conversion: smaller type promoted to bigger */
    printf("int + float  : %d + %.1f = %.2f (int promoted to float)\n", i, f, i + f);
    printf("char + int   : '%c' + 2 = %d (char promoted to int)\n", ch, ch + 2);

    /* Integer division truncates */
    printf("int / int    : %d / %d = %d\n", i, j, i / j);

    /* Explicit conversion (cast) */
    printf("cast         : (float)%d / %d = %.2f\n", i, j, (float)i / j);

    /* Assignment conversion: a double stored in an int loses the fraction */
    double pi = 3.99;
    int whole = (int)pi;
    printf("(int)%.2f    = %d (truncated, not rounded)\n", pi, whole);

    /* Rounding manually */
    printf("round 3.99   = %d\n", (int)(pi + 0.5));

    /* int to char */
    int code = 98;
    printf("(char)%d     = '%c'\n", code, (char)code);

    /* Average of marks: a classic bug and its fix */
    int m1 = 70, m2 = 75, m3 = 81;
    float wrong = (m1 + m2 + m3) / 3;      /* integer division first */
    float right = (m1 + m2 + m3) / 3.0f;
    printf("average wrong = %.2f, right = %.2f\n", wrong, right);
    return 0;
}
