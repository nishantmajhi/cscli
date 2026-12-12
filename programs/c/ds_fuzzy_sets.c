/* Course: CSC165 Discrete Structures
 * Unit 1.2: Fuzzy Sets and Membership Functions, Fuzzy Set Operations
 * Membership degrees in [0,1]; fuzzy union (max), intersection (min),
 * complement (1 - m), plus a triangular membership function for "warm".
 * Build: gcc -Wall -Wextra -std=c11 ds_fuzzy_sets.c -o ds_fuzzy_sets
 * Run:   ./ds_fuzzy_sets        (no input)
 */
#include <stdio.h>

#define N 5

double maxd(double a, double b) { return a > b ? a : b; }
double mind(double a, double b) { return a < b ? a : b; }

/* Triangular membership: 0 at a, rising to 1 at b, falling to 0 at c */
double triangular(double x, double a, double b, double c) {
    if (x <= a || x >= c) return 0.0;
    if (x <= b) return (x - a) / (b - a);
    return (c - x) / (c - b);
}

void printFuzzy(const char *name, const char *elem[], const double m[]) {
    printf("%-8s = {", name);
    for (int i = 0; i < N; i++)
        printf("%s%.1f/%s", i ? ", " : "", m[i], elem[i]);
    printf("}\n");
}

int main(void) {
    const char *elem[N] = {"Ram", "Sita", "Hari", "Gita", "Mohan"};
    double tall[N] = {0.9, 0.4, 0.7, 0.2, 1.0};    /* degree of "tall" */
    double fast[N] = {0.3, 0.8, 0.7, 0.5, 0.1};    /* degree of "fast" */
    double u[N], in[N], ct[N];

    for (int i = 0; i < N; i++) {
        u[i] = maxd(tall[i], fast[i]);
        in[i] = mind(tall[i], fast[i]);
        ct[i] = 1.0 - tall[i];
    }
    printFuzzy("Tall", elem, tall);
    printFuzzy("Fast", elem, fast);
    printFuzzy("T u F", elem, u);
    printFuzzy("T n F", elem, in);
    printFuzzy("not T", elem, ct);

    printf("\nMembership in \"warm\" (triangle 15C-25C-35C):\n");
    for (int t = 10; t <= 40; t += 5)
        printf("  %2d C -> %.2f\n", t, triangular(t, 15, 25, 35));
    return 0;
}
