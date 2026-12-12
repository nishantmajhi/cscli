/* Course: CSC115 C Programming
 * Unit 10: File Handling in C - Input/Output Operations in File
 * Keeps employee records in a text file with fprintf/fscanf: writes
 * records, appends one, reads all back, searches and computes totals.
 * Build: gcc -Wall -Wextra -std=c11 employee_records_file.c -o employee_records_file
 * Run:   ./employee_records_file        (creates employees.txt in the current directory)
 */
#include <stdio.h>
#include <string.h>

struct Employee {
    int id;
    char name[30];
    char dept[20];
    float salary;
};

int main(void) {
    struct Employee staff[] = {
        {101, "Ram", "Accounts", 45000},
        {102, "Sita", "IT", 62000},
        {103, "Hari", "Sales", 38000},
    };
    const char *fname = "employees.txt";

    FILE *fp = fopen(fname, "w");                  /* "w" creates/truncates */
    if (fp == NULL) { perror("fopen"); return 1; }
    for (int i = 0; i < 3; i++)
        fprintf(fp, "%d %s %s %.2f\n", staff[i].id, staff[i].name, staff[i].dept, staff[i].salary);
    fclose(fp);

    fp = fopen(fname, "a");                        /* "a" appends at the end */
    if (fp == NULL) { perror("fopen"); return 1; }
    fprintf(fp, "%d %s %s %.2f\n", 104, "Gita", "IT", 71000.0);
    fclose(fp);

    fp = fopen(fname, "r");
    if (fp == NULL) { perror("fopen"); return 1; }
    struct Employee e;
    float total = 0;
    int count = 0;
    printf("%-5s %-10s %-10s %10s\n", "ID", "Name", "Dept", "Salary");
    while (fscanf(fp, "%d %29s %19s %f", &e.id, e.name, e.dept, &e.salary) == 4) {
        printf("%-5d %-10s %-10s %10.2f\n", e.id, e.name, e.dept, e.salary);
        total += e.salary;
        count++;
    }
    printf("Employees: %d, total salary: %.2f, average: %.2f\n", count, total, total / count);

    rewind(fp);                                    /* back to the start for a search */
    printf("Employees in IT:\n");
    while (fscanf(fp, "%d %29s %19s %f", &e.id, e.name, e.dept, &e.salary) == 4)
        if (strcmp(e.dept, "IT") == 0)
            printf("  %s (%.2f)\n", e.name, e.salary);
    fclose(fp);
    return 0;
}
