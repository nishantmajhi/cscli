/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Decision Making and Branching (goto)
 * Unconditional jump with goto and a label; shown for completeness,
 * structured loops are preferred in real code.
 * Build: gcc -Wall -Wextra -std=c11 goto_statement.c -o goto_statement
 * Run:   ./goto_statement        (no input)
 */
#include <stdio.h>

int main(void) {
    int i = 1;

loop_start:                       /* a label */
    printf("%d ", i);
    i++;
    if (i <= 10)
        goto loop_start;          /* jump back: behaves like a loop */
    printf("\n");

    /* goto is sometimes used to leave deeply nested loops at once */
    for (int r = 0; r < 5; r++) {
        for (int c = 0; c < 5; c++) {
            if (r * c == 6) {
                printf("First r*c == 6 at r=%d, c=%d\n", r, c);
                goto done;
            }
        }
    }
done:
    printf("Finished.\n");
    return 0;
}
