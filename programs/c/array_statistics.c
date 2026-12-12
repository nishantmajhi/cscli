/* Course: CSC115 C Programming
 * Unit 6: Arrays - Single Dimensional Array
 * Sum, average, max, min, standard deviation, reversing an array,
 * inserting and deleting an element at a position.
 * Build: gcc -Wall -Wextra -std=c11 array_statistics.c -o array_statistics -lm
 * Run:   ./array_statistics        (no input)
 */
#include <stdio.h>
#include <math.h>
#define MAX 20

void show(const char *label, const int a[], int n) {
    printf("%-18s", label);
    for (int i = 0; i < n; i++) printf("%d ", a[i]);
    printf("\n");
}

int main(void) {
    int a[MAX] = {45, 12, 78, 34, 89, 23, 56};
    int n = 7;
    show("Array:", a, n);

    int sum = 0, max = a[0], min = a[0];
    for (int i = 0; i < n; i++) {
        sum += a[i];
        if (a[i] > max) max = a[i];
        if (a[i] < min) min = a[i];
    }
    double mean = (double)sum / n, var = 0;
    for (int i = 0; i < n; i++) var += (a[i] - mean) * (a[i] - mean);
    printf("Sum=%d Mean=%.2f Max=%d Min=%d StdDev=%.2f\n", sum, mean, max, min, sqrt(var / n));

    for (int i = 0, j = n - 1; i < j; i++, j--) {   /* reverse in place */
        int t = a[i]; a[i] = a[j]; a[j] = t;
    }
    show("Reversed:", a, n);

    int pos = 2, value = 100;                      /* insert at index 2 */
    for (int i = n; i > pos; i--) a[i] = a[i - 1];
    a[pos] = value;
    n++;
    show("Insert 100 @2:", a, n);

    pos = 4;                                       /* delete index 4 */
    for (int i = pos; i < n - 1; i++) a[i] = a[i + 1];
    n--;
    show("Delete @4:", a, n);
    return 0;
}
