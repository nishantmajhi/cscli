/* Course: CSC115 C Programming
 * Unit 8: Structure and Union - Array of structure, passing to function
 * Student result processing: total, percentage, division, ranking
 * by sorting an array of structures, and the class topper.
 * Build: gcc -Wall -Wextra -std=c11 student_marksheet.c -o student_marksheet
 * Run:   ./student_marksheet        (no input)
 */
#include <stdio.h>
#define SUBJECTS 3

struct Student {
    int roll;
    char name[20];
    int marks[SUBJECTS];
    int total;
    float percent;
};

const char *division(const struct Student *s) {
    for (int i = 0; i < SUBJECTS; i++)
        if (s->marks[i] < 40) return "Fail";
    if (s->percent >= 80) return "Distinction";
    if (s->percent >= 60) return "First";
    if (s->percent >= 45) return "Second";
    return "Third";
}

void computeResult(struct Student *s) {
    s->total = 0;
    for (int i = 0; i < SUBJECTS; i++) s->total += s->marks[i];
    s->percent = s->total / (float)SUBJECTS;
}

void sortByTotal(struct Student list[], int n) {
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < n - 1 - i; j++)
            if (list[j].total < list[j + 1].total) {
                struct Student t = list[j];   /* whole structures can be assigned */
                list[j] = list[j + 1];
                list[j + 1] = t;
            }
}

int main(void) {
    struct Student cls[] = {
        {1, "Aarav", {78, 85, 69}, 0, 0},
        {2, "Bina", {92, 88, 95}, 0, 0},
        {3, "Chandra", {35, 60, 55}, 0, 0},
        {4, "Deepa", {66, 58, 71}, 0, 0},
    };
    int n = sizeof cls / sizeof cls[0];
    for (int i = 0; i < n; i++) computeResult(&cls[i]);
    sortByTotal(cls, n);

    printf("%-4s %-4s %-8s %4s %4s %4s %6s %7s  %s\n", "Rank", "Roll", "Name",
           "S1", "S2", "S3", "Total", "Percent", "Division");
    for (int i = 0; i < n; i++)
        printf("%-4d %-4d %-8s %4d %4d %4d %6d %6.2f%%  %s\n", i + 1, cls[i].roll, cls[i].name,
               cls[i].marks[0], cls[i].marks[1], cls[i].marks[2], cls[i].total,
               cls[i].percent, division(&cls[i]));
    printf("Topper: %s with %.2f%%\n", cls[0].name, cls[0].percent);
    return 0;
}
