/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Conditional Statements (nested if,
 * else-if ladder). Largest of three numbers and a grade calculator.
 * Build: gcc -Wall -Wextra -std=c11 largest_of_three.c -o largest_of_three
 * Run:   ./largest_of_three        (no input; uses sample values)
 */
#include <stdio.h>

int main(void) {
    int a = 34, b = 78, c = 56;

    /* Nested if-else */
    int largest;
    if (a > b) {
        if (a > c) largest = a; else largest = c;
    } else {
        if (b > c) largest = b; else largest = c;
    }
    printf("Largest of %d, %d, %d is %d\n\n", a, b, c, largest);

    /* else-if ladder: grade from percentage */
    float percents[] = {92.0f, 74.5f, 61.0f, 48.0f, 30.0f};
    for (int i = 0; i < 5; i++) {
        float p = percents[i];
        const char *div;
        if (p >= 80)      div = "Distinction";
        else if (p >= 65) div = "First Division";
        else if (p >= 50) div = "Second Division";
        else if (p >= 40) div = "Pass";
        else              div = "Fail";
        printf("%5.1f%% -> %s\n", p, div);
    }

    /* Leap year using logical operators */
    int years[] = {1900, 2000, 2024, 2023};
    printf("\n");
    for (int i = 0; i < 4; i++) {
        int y = years[i];
        int leap = (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0);
        printf("%d is %sa leap year\n", y, leap ? "" : "not ");
    }
    return 0;
}
