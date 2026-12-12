/* Course: CSC115 C Programming
 * Unit 6/7: Arrays and Passing Arrays to Function
 * Selection sort (ascending) and insertion sort (descending) written as
 * functions that modify the caller's array (see bubble_sort.c too).
 * Build: gcc -Wall -Wextra -std=c11 selection_insertion_sort.c -o selection_insertion_sort
 * Run:   ./selection_insertion_sort        (no input)
 */
#include <stdio.h>

void printArray(const char *label, const int a[], int n) {
    printf("%-20s", label);
    for (int i = 0; i < n; i++) printf("%d ", a[i]);
    printf("\n");
}

void selectionSort(int a[], int n) {
    for (int i = 0; i < n - 1; i++) {
        int min = i;                         /* find smallest in a[i..n-1] */
        for (int j = i + 1; j < n; j++)
            if (a[j] < a[min]) min = j;
        int t = a[i]; a[i] = a[min]; a[min] = t;
    }
}

void insertionSortDesc(int a[], int n) {
    for (int i = 1; i < n; i++) {
        int key = a[i], j = i - 1;
        while (j >= 0 && a[j] < key) {       /* shift smaller ones right */
            a[j + 1] = a[j];
            j--;
        }
        a[j + 1] = key;
    }
}

int main(void) {
    int a[] = {29, 10, 14, 37, 13, 5, 88};
    int b[] = {29, 10, 14, 37, 13, 5, 88};
    int n = sizeof a / sizeof a[0];
    printArray("Original:", a, n);
    selectionSort(a, n);
    printArray("Selection (asc):", a, n);
    insertionSortDesc(b, n);
    printArray("Insertion (desc):", b, n);
    return 0;
}
