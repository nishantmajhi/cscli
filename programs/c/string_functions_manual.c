/* Course: CSC115 C Programming
 * Unit 6: Arrays - String Library Functions (written by hand)
 * Implements string length, copy, concatenation, compare, reverse and
 * case conversion without <string.h>, relying on the null character.
 * Build: gcc -Wall -Wextra -std=c11 string_functions_manual.c -o string_functions_manual
 * Run:   ./string_functions_manual        (no input)
 */
#include <stdio.h>

int myStrlen(const char s[]) {
    int i = 0;
    while (s[i] != '\0') i++;        /* count until the null character */
    return i;
}

void myStrcpy(char dest[], const char src[]) {
    int i = 0;
    while ((dest[i] = src[i]) != '\0') i++;   /* copies the '\0' too */
}

void myStrcat(char dest[], const char src[]) {
    int i = myStrlen(dest), j = 0;
    while (src[j] != '\0') dest[i++] = src[j++];
    dest[i] = '\0';
}

int myStrcmp(const char a[], const char b[]) {
    int i = 0;
    while (a[i] != '\0' && a[i] == b[i]) i++;
    return (unsigned char)a[i] - (unsigned char)b[i];   /* <0, 0 or >0 */
}

void myStrrev(char s[]) {
    for (int i = 0, j = myStrlen(s) - 1; i < j; i++, j--) {
        char t = s[i]; s[i] = s[j]; s[j] = t;
    }
}

void myStrupr(char s[]) {
    for (int i = 0; s[i]; i++)
        if (s[i] >= 'a' && s[i] <= 'z') s[i] = s[i] - 'a' + 'A';
}

int main(void) {
    char s1[50] = "Hello", s2[] = "World", copy[50];
    printf("length(\"%s\") = %d\n", s1, myStrlen(s1));
    myStrcpy(copy, s1);
    printf("copy          = \"%s\"\n", copy);
    myStrcat(s1, ", ");
    myStrcat(s1, s2);
    printf("concatenated  = \"%s\"\n", s1);
    printf("compare(\"apple\",\"apricot\") = %d\n", myStrcmp("apple", "apricot"));
    printf("compare(\"same\",\"same\")     = %d\n", myStrcmp("same", "same"));
    myStrrev(copy);
    printf("reverse       = \"%s\"\n", copy);
    myStrupr(s1);
    printf("uppercase     = \"%s\"\n", s1);
    return 0;
}
