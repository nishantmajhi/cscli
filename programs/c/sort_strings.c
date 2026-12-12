/* Course: CSC115 C Programming
 * Unit 6: Arrays - 2D Character Arrays and String Functions
 * Sorts a list of names alphabetically with strcmp/strcpy on a
 * two-dimensional char array, then searches for a name.
 * Build: gcc -Wall -Wextra -std=c11 sort_strings.c -o sort_strings
 * Run:   ./sort_strings        (no input)
 */
#include <stdio.h>
#include <string.h>

int main(void) {
    char names[][20] = {"Ram", "Sita", "Hari", "Gita", "Bikash", "Anita"};
    int n = sizeof names / sizeof names[0];
    char temp[20];

    for (int i = 0; i < n - 1; i++)
        for (int j = i + 1; j < n; j++)
            if (strcmp(names[i], names[j]) > 0) {   /* out of order: swap */
                strcpy(temp, names[i]);
                strcpy(names[i], names[j]);
                strcpy(names[j], temp);
            }

    printf("Names in alphabetical order:\n");
    for (int i = 0; i < n; i++) printf("  %d. %s\n", i + 1, names[i]);

    const char *key = "Hari";
    for (int i = 0; i < n; i++)
        if (strcmp(names[i], key) == 0)
            printf("\"%s\" found at position %d\n", key, i + 1);
    return 0;
}
