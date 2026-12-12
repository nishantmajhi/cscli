/* Course: CSC115 C Programming
 * Unit 8: Structure and Union - Bit fields in structures
 * Packs several small values into one word using bit fields and shows
 * the saving in size and what happens when a value does not fit.
 * Build: gcc -Wall -Wextra -std=c11 bit_fields.c -o bit_fields
 * Run:   ./bit_fields        (no input)
 */
#include <stdio.h>

struct Date {
    unsigned int day   : 5;   /* 1-31 needs 5 bits */
    unsigned int month : 4;   /* 1-12 needs 4 bits */
    unsigned int year  : 12;  /* 0-4095 */
};

struct DateNormal {
    unsigned int day, month, year;
};

struct Flags {
    unsigned int isAdmin  : 1;
    unsigned int isActive : 1;
    unsigned int level    : 3;   /* 0..7 */
};

int main(void) {
    struct Date d = {15, 8, 2024};
    printf("Date: %u/%u/%u\n", d.day, d.month, d.year);
    printf("sizeof(struct Date with bit fields) = %zu bytes\n", sizeof(struct Date));
    printf("sizeof(struct DateNormal)           = %zu bytes\n", sizeof(struct DateNormal));

    struct Flags f = {1, 0, 5};
    printf("Flags: admin=%u active=%u level=%u\n", f.isAdmin, f.isActive, f.level);
    unsigned int nine = 9;
    f.level = nine;   /* only 3 bits: 9 (1001) is stored as 1 (001) */
    printf("After f.level = 9 -> level=%u (value wrapped to 3 bits)\n", f.level);
    return 0;
}
