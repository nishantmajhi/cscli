/* Course: CSC115 C Programming
 * Unit 2: Elements of C - C Tokens, Escape Sequences, Delimiters
 * Shows the six kinds of C tokens (keywords, identifiers, constants,
 * strings, operators, special symbols) and the common escape sequences.
 * Build: gcc -Wall -Wextra -std=c11 escape_sequences_tokens.c -o escape_sequences_tokens
 * Run:   ./escape_sequences_tokens        (no input)
 */
#include <stdio.h>

int main(void) {
    /* Tokens in the line below:
     *   int        -> keyword
     *   count      -> identifier
     *   =  +       -> operators
     *   10  5      -> constants
     *   ;          -> special symbol (delimiter that ends a statement) */
    int count = 10 + 5;
    char grade = 'A';            /* character constant */
    const char *msg = "C tokens"; /* string literal */

    printf("count = %d, grade = %c, msg = %s\n\n", count, grade, msg);

    printf("Escape sequences:\n");
    printf("  newline   \\n : line1\n             line2\n");
    printf("  tab       \\t : [\t]\n");
    printf("  backslash \\\\ : \\\n");
    printf("  quote     \\\" : \"quoted\"\n");
    printf("  apostrophe \\' : \'\n");
    printf("  percent   %%%% : 100%%\n");
    printf("  octal     \\101 : \101   hex \\x42 : \x42\n");
    printf("  carriage return \\r : XXXXX\rabc (abc overwrote XXX)\n");
    printf("  backspace \\b : AB\bC (C replaced B)\n");
    printf("  null char \\0 ends a string: \"%s\"\n", "visible\0hidden");
    printf("  bell \\a is a beep on most terminals.\a\n");

    /* Delimiters: ; ends statements, , separates items, {} group
     * statements into blocks, () enclose arguments, [] index arrays. */
    int a[3] = {1, 2, 3};
    printf("\nDelimiters in use: a[0]=%d, a[1]=%d, a[2]=%d\n", a[0], a[1], a[2]);
    return 0;
}
