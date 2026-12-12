/* Course: CSC165 Discrete Structures
 * Unit 6.1: N-ary Relations with Applications (relational databases)
 * A 4-ary relation stored as a table of tuples, with the selection,
 * projection and join operators used by database query languages.
 * Build: gcc -Wall -Wextra -std=c11 ds_nary_relations.c -o ds_nary_relations
 * Run:   ./ds_nary_relations        (no input)
 */
#include <stdio.h>
#include <string.h>

typedef struct { char name[12]; int id; char major[12]; double gpa; } Student;  /* 4-tuple */
typedef struct { int id; char course[8]; } Enrolment;                           /* 2-tuple */

int main(void) {
    Student R[] = {
        {"Ackermann", 231455, "CS", 3.88}, {"Adams", 888323, "Physics", 3.45},
        {"Chou", 102147, "CS", 3.49},      {"Goodfriend", 453876, "Math", 3.45},
        {"Rao", 678543, "Math", 3.90},     {"Stevens", 786576, "Psych", 2.99},
    };
    Enrolment E[] = {{231455, "CSC165"}, {102147, "CSC165"}, {678543, "MTH112"},
                     {231455, "CSC211"}, {888323, "PHY113"}};
    int nr = 6, ne = 5;

    printf("Relation R(Name, ID, Major, GPA): %d tuples, degree 4\n", nr);
    for (int i = 0; i < nr; i++)
        printf("  (%s, %d, %s, %.2f)\n", R[i].name, R[i].id, R[i].major, R[i].gpa);

    printf("\nSelection s[Major = CS](R):\n");
    for (int i = 0; i < nr; i++)
        if (strcmp(R[i].major, "CS") == 0)
            printf("  (%s, %d, %s, %.2f)\n", R[i].name, R[i].id, R[i].major, R[i].gpa);

    printf("\nProjection P[Major](R) (duplicate tuples removed):\n");
    for (int i = 0; i < nr; i++) {
        int dup = 0;
        for (int j = 0; j < i; j++)
            if (strcmp(R[i].major, R[j].major) == 0) dup = 1;
        if (!dup) printf("  (%s)\n", R[i].major);
    }

    printf("\nJoin R and E on ID -> (Name, ID, Course):\n");
    for (int i = 0; i < nr; i++)
        for (int j = 0; j < ne; j++)
            if (R[i].id == E[j].id) printf("  (%s, %d, %s)\n", R[i].name, R[i].id, E[j].course);

    int unique = 1;   /* ID is a primary key if no two tuples share it */
    for (int i = 0; i < nr; i++)
        for (int j = i + 1; j < nr; j++)
            if (R[i].id == R[j].id) unique = 0;
    printf("\nIs ID a primary key of R? %s\n", unique ? "yes (all IDs distinct)" : "no");
    return 0;
}
