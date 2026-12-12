/* Course: CSC115 C Programming
 * Unit 4/5: Operators and Looping
 * Converts decimal to binary, octal and hexadecimal using division,
 * and binary back to decimal; compares with printf's %o and %X.
 * Build: gcc -Wall -Wextra -std=c11 number_system_conversion.c -o number_system_conversion
 * Run:   ./number_system_conversion        (no input)
 */
#include <stdio.h>

void toBase(unsigned int n, unsigned int base) {
    char digits[] = "0123456789ABCDEF", buf[33];
    int i = 0;
    if (n == 0) buf[i++] = '0';
    while (n > 0) {
        buf[i++] = digits[n % base];   /* remainders give digits, last first */
        n /= base;
    }
    while (i > 0) putchar(buf[--i]);
}

int binaryToDecimal(const char *bin) {
    int value = 0;
    for (int i = 0; bin[i]; i++)
        value = value * 2 + (bin[i] - '0');
    return value;
}

int main(void) {
    unsigned int nums[] = {10, 255, 1000, 2024};
    for (int i = 0; i < 4; i++) {
        unsigned int n = nums[i];
        printf("%5u -> bin ", n);
        toBase(n, 2);
        printf(", oct ");
        toBase(n, 8);
        printf(" (%%o: %o), hex ", n);
        toBase(n, 16);
        printf(" (%%X: %X)\n", n);
    }
    printf("binary 101101 -> decimal %d\n", binaryToDecimal("101101"));
    return 0;
}
