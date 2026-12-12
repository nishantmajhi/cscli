/* Course: CSC115 C Programming
 * Unit 3/5: Input/Output and Control Statements
 * An interactive menu-driven calculator: reads choices with scanf,
 * validates input, loops with do-while and branches with switch.
 * Build: gcc -Wall -Wextra -std=c11 menu_calculator.c -o menu_calculator
 * Run:   ./menu_calculator    (e.g. printf '1 4 5\n4 9 0\n0\n' | ./menu_calculator)
 */
#include <stdio.h>

int main(void) {
    int choice;
    double a, b;
    do {
        printf("\n1.Add 2.Subtract 3.Multiply 4.Divide 0.Exit\nChoice: ");
        if (scanf("%d", &choice) != 1) {
            printf("Invalid input.\n");
            break;
        }
        if (choice == 0) break;
        if (choice < 0 || choice > 4) {
            printf("No such option.\n");
            continue;
        }
        printf("Enter two numbers: ");
        if (scanf("%lf %lf", &a, &b) != 2) {
            printf("Invalid numbers.\n");
            break;
        }
        switch (choice) {
        case 1: printf("%.2f + %.2f = %.2f\n", a, b, a + b); break;
        case 2: printf("%.2f - %.2f = %.2f\n", a, b, a - b); break;
        case 3: printf("%.2f * %.2f = %.2f\n", a, b, a * b); break;
        case 4:
            if (b == 0) printf("Error: division by zero\n");
            else printf("%.2f / %.2f = %.2f\n", a, b, a / b);
            break;
        }
    } while (1);
    printf("Goodbye.\n");
    return 0;
}
