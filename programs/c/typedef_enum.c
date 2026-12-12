/* Course: CSC115 C Programming
 * Unit 2: Elements of C - User Defined Data Types (typedef and enum)
 * typedef gives a new name to an existing type; enum defines a set of
 * named integer constants.
 * Build: gcc -Wall -Wextra -std=c11 typedef_enum.c -o typedef_enum
 * Run:   ./typedef_enum        (no input)
 */
#include <stdio.h>

typedef unsigned int uint;      /* alias for a basic type */
typedef float Marks;

enum Weekday { SUN, MON, TUE, WED, THU, FRI, SAT };  /* SUN=0 ... SAT=6 */
enum Color { RED = 1, GREEN = 5, BLUE };             /* BLUE becomes 6 */

typedef struct {               /* typedef with an anonymous structure */
    char name[20];
    Marks marks;
} Student;

const char *dayName(enum Weekday d) {
    static const char *names[] = {"Sunday", "Monday", "Tuesday", "Wednesday",
                                  "Thursday", "Friday", "Saturday"};
    return names[d];
}

int main(void) {
    uint total = 250;
    Student s = {"Sita", 78.5f};
    printf("uint total = %u\n", total);
    printf("Student: %s, marks %.1f\n\n", s.name, s.marks);

    for (enum Weekday d = SUN; d <= SAT; d++) {
        printf("%d -> %-9s %s\n", d, dayName(d),
               (d == SAT) ? "(holiday in Nepal)" : "");
    }
    printf("\nRED=%d GREEN=%d BLUE=%d\n", RED, GREEN, BLUE);

    enum Color c = GREEN;
    switch (c) {
    case RED:   printf("Color is red\n"); break;
    case GREEN: printf("Color is green\n"); break;
    case BLUE:  printf("Color is blue\n"); break;
    }
    return 0;
}
