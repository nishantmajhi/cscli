/* Course: CSC115 C Programming
 * Unit 7: Functions - arguments to main()
 * Reads command-line arguments with argc/argv and adds the numeric
 * ones with atoi/atof.
 * Build: gcc -Wall -Wextra -std=c11 command_line_arguments.c -o command_line_arguments
 * Run:   ./command_line_arguments 10 20 3.5 hello
 */
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    printf("argc = %d\n", argc);
    for (int i = 0; i < argc; i++)
        printf("argv[%d] = \"%s\"\n", i, argv[i]);   /* argv[0] is the program name */

    if (argc < 2) {
        printf("Usage: %s num1 num2 ...\n", argv[0]);
        return 0;
    }
    double sum = 0;
    for (int i = 1; i < argc; i++) {
        char *end;
        double v = strtod(argv[i], &end);
        if (*end == '\0')
            sum += v;
        else
            printf("Skipping non-number \"%s\"\n", argv[i]);
    }
    printf("Sum of numeric arguments = %.2f\n", sum);
    return 0;
}
