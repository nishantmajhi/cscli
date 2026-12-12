/* Course: CSC165 Discrete Structures
 * Unit 1.1: Sets - Set Operations, Computer Representation of Sets
 * Union, intersection, difference, symmetric difference, complement
 * and subset test, using bit strings over a universal set U = {1..10}.
 * Build: gcc -Wall -Wextra -std=c11 ds_set_operations.c -o ds_set_operations
 * Run:   ./ds_set_operations        (no input)
 */
#include <stdio.h>

#define U_SIZE 10                 /* universal set U = {1, 2, ..., 10} */
typedef unsigned int Set;         /* bit i-1 is 1 when element i is in the set */

Set makeSet(const int elems[], int n) {
    Set s = 0;
    for (int i = 0; i < n; i++)
        s |= 1u << (elems[i] - 1);
    return s;
}

void printSet(const char *name, Set s) {
    printf("%-10s = {", name);
    int first = 1;
    for (int i = 1; i <= U_SIZE; i++)
        if (s & (1u << (i - 1))) {
            printf(first ? "%d" : ", %d", i);
            first = 0;
        }
    printf("}   bits: ");
    for (int i = U_SIZE; i >= 1; i--)       /* bit string, element 10 on the left */
        putchar(s & (1u << (i - 1)) ? '1' : '0');
    printf("\n");
}

int main(void) {
    const Set U = (1u << U_SIZE) - 1;
    int a[] = {1, 2, 3, 4, 5}, b[] = {4, 5, 6, 7}, c[] = {2, 4};
    Set A = makeSet(a, 5), B = makeSet(b, 4), C = makeSet(c, 2);

    printSet("A", A);
    printSet("B", B);
    printSet("C", C);
    printSet("A u B", A | B);          /* union = bitwise OR */
    printSet("A n B", A & B);          /* intersection = AND */
    printSet("A - B", A & ~B);         /* difference */
    printSet("A (+) B", A ^ B);        /* symmetric difference = XOR */
    printSet("A'", U & ~A);            /* complement relative to U */

    printf("C subset of A? %s\n", (C & ~A) == 0 ? "yes" : "no");
    printf("C subset of B? %s\n", (C & ~B) == 0 ? "yes" : "no");

    int card = 0;
    for (Set t = A | B; t; t &= t - 1) card++;   /* count 1 bits */
    printf("|A u B| = %d\n", card);

    /* De Morgan's law check: (A u B)' = A' n B' */
    printf("De Morgan (A u B)' == A' n B' ? %s\n",
           (U & ~(A | B)) == ((U & ~A) & (U & ~B)) ? "true" : "false");
    return 0;
}
