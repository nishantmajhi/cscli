/* Course: CSC115 C Programming
 * Unit 2: Elements of C - Structure of a C program (preprocessor)
 * #define constants and function-like macros, macro pitfalls,
 * conditional compilation (#if/#ifdef) and predefined macros.
 * Build: gcc -Wall -Wextra -std=c11 preprocessor_macros.c -o preprocessor_macros
 *        (try also: gcc -DDEBUG ... to enable the debug lines)
 * Run:   ./preprocessor_macros        (no input)
 */
#include <stdio.h>

#define PI 3.14159
#define AREA(r) (PI * (r) * (r))
#define SQUARE_BAD(x) x * x          /* missing parentheses: a classic bug */
#define SQUARE(x) ((x) * (x))
#define MAX(a, b) ((a) > (b) ? (a) : (b))
#define STR(x) #x                    /* stringizing operator */
#define CONCAT(a, b) a##b            /* token pasting operator */
#define VERSION 2

int main(void) {
    int CONCAT(my, Var) = 10;        /* becomes: int myVar = 10; */
    printf("AREA(2)          = %.4f\n", AREA(2));
    printf("SQUARE_BAD(2+3)  = %d  (expands to 2+3*2+3)\n", SQUARE_BAD(2 + 3));
    printf("SQUARE(2+3)      = %d\n", SQUARE(2 + 3));
    printf("MAX(7, 12)       = %d\n", MAX(7, 12));
    printf("STR(hello world) = %s\n", STR(hello world));
    printf("myVar            = %d\n", myVar);

#if VERSION >= 2
    printf("Compiled as version %d (new features on)\n", VERSION);
#else
    printf("Old version\n");
#endif

#ifdef DEBUG
    printf("DEBUG is defined\n");
#else
    printf("DEBUG is not defined (compile with -DDEBUG)\n");
#endif

    printf("File %s, line %d, compiled %s %s\n", __FILE__, __LINE__, __DATE__, __TIME__);
    printf("C standard version: %ld\n", __STDC_VERSION__);
    return 0;
}
