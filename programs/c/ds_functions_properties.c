/* Course: CSC165 Discrete Structures
 * Unit 1.2: Functions - Injective, Surjective, Bijective, Inverse and
 * Composite Functions on finite sets.
 * A function f: {0..n-1} -> {0..m-1} is stored as an array f[x].
 * Build: gcc -Wall -Wextra -std=c11 ds_functions_properties.c -o ds_functions_properties
 * Run:   ./ds_functions_properties        (no input)
 */
#include <stdio.h>

int isInjective(const int f[], int n, int m) {
    int hit[32] = {0};
    (void)m;
    for (int x = 0; x < n; x++)
        if (hit[f[x]]++) return 0;     /* two inputs map to the same output */
    return 1;
}

int isSurjective(const int f[], int n, int m) {
    int hit[32] = {0};
    for (int x = 0; x < n; x++) hit[f[x]] = 1;
    for (int y = 0; y < m; y++)
        if (!hit[y]) return 0;         /* some y has no pre-image */
    return 1;
}

void report(const char *name, const int f[], int n, int m) {
    printf("%s: ", name);
    for (int x = 0; x < n; x++) printf("%d->%d ", x, f[x]);
    int inj = isInjective(f, n, m), sur = isSurjective(f, n, m);
    printf("\n   one-to-one: %s, onto: %s, bijection: %s\n",
           inj ? "yes" : "no", sur ? "yes" : "no", inj && sur ? "yes" : "no");
}

int main(void) {
    int f[] = {2, 0, 3, 1};          /* {0,1,2,3} -> {0,1,2,3} */
    int g[] = {1, 1, 0, 2};          /* {0,1,2,3} -> {0,1,2}   */
    int h[] = {0, 2, 4};             /* {0,1,2}   -> {0..4}    */
    report("f", f, 4, 4);
    report("g", g, 4, 3);
    report("h", h, 3, 5);

    /* f is a bijection, so it has an inverse: finv[f[x]] = x */
    int finv[4];
    for (int x = 0; x < 4; x++) finv[f[x]] = x;
    report("f^-1", finv, 4, 4);

    /* composition (g o f)(x) = g(f(x)) */
    int gof[4];
    for (int x = 0; x < 4; x++) gof[x] = g[f[x]];
    report("g o f", gof, 4, 3);

    /* f o f^-1 must be the identity */
    printf("f o f^-1 : ");
    for (int x = 0; x < 4; x++) printf("%d->%d ", x, f[finv[x]]);
    printf("(identity)\n");
    return 0;
}
