/* Course: CSC115 C Programming
 * Unit 5/7: Looping and Functions
 * GCD (HCF) by repeated subtraction, by Euclid's loop and by recursion,
 * and LCM using lcm = a*b / gcd.
 * Build: gcc -Wall -Wextra -std=c11 gcd_lcm.c -o gcd_lcm
 * Run:   ./gcd_lcm        (no input)
 */
#include <stdio.h>

int gcdSubtract(int a, int b) {
    while (a != b) {
        if (a > b) a -= b; else b -= a;
    }
    return a;
}

int gcdLoop(int a, int b) {
    while (b != 0) {
        int r = a % b;
        a = b;
        b = r;
    }
    return a;
}

int gcdRecursive(int a, int b) {
    return b == 0 ? a : gcdRecursive(b, a % b);
}

int main(void) {
    int pairs[][2] = {{12, 18}, {48, 180}, {17, 5}, {270, 192}};
    for (int i = 0; i < 4; i++) {
        int a = pairs[i][0], b = pairs[i][1];
        int g = gcdLoop(a, b);
        printf("a=%3d b=%3d  gcd(sub)=%d gcd(loop)=%d gcd(rec)=%d  lcm=%d\n",
               a, b, gcdSubtract(a, b), g, gcdRecursive(a, b), a / g * b);
    }
    return 0;
}
