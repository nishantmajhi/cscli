/* Course: CSC115 C Programming
 * Unit 5: Control Statement - Decision Making and Looping
 * Armstrong numbers: a number equal to the sum of its digits each
 * raised to the number of digits (e.g. 153 = 1^3 + 5^3 + 3^3).
 * Build: gcc -Wall -Wextra -std=c11 armstrong_number.c -o armstrong_number
 * Run:   ./armstrong_number        (no input)
 */
#include <stdio.h>

int power(int base, int exp) {
    int result = 1;
    while (exp-- > 0)
        result *= base;
    return result;
}

int isArmstrong(int n) {
    int digits = 0, temp = n, sum = 0;
    do {                       /* count digits */
        digits++;
        temp /= 10;
    } while (temp != 0);
    for (temp = n; temp != 0; temp /= 10)
        sum += power(temp % 10, digits);
    return sum == n;
}

int main(void) {
    printf("153 is %san Armstrong number\n", isArmstrong(153) ? "" : "not ");
    printf("123 is %san Armstrong number\n", isArmstrong(123) ? "" : "not ");
    printf("\nArmstrong numbers from 1 to 99999:\n");
    for (int n = 1; n <= 99999; n++)
        if (isArmstrong(n))
            printf("%d ", n);
    printf("\n");
    return 0;
}
