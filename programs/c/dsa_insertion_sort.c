/* Course: CSC211 Data Structures and Algorithms
 * Unit 6.2: Comparison Sorting - Insertion Sort
 * Takes the next element and inserts it into the sorted prefix by
 * shifting larger elements right. Best O(n) (sorted input), worst
 * O(n^2); stable, in place, good for small or nearly sorted data.
 * Build: gcc -Wall -Wextra -std=c11 dsa_insertion_sort.c -o dsa_insertion_sort
 * Run:   ./dsa_insertion_sort        (no input)
 */
#include <stdio.h>

void print(const char *label, const int a[], int n) {
    printf("%-10s", label);
    for (int i = 0; i < n; i++) printf("%3d", a[i]);
    printf("\n");
}

int insertionSort(int a[], int n, int trace) {
    int shifts = 0;
    for (int i = 1; i < n; i++) {
        int key = a[i], j = i - 1;
        while (j >= 0 && a[j] > key) {
            a[j + 1] = a[j];          /* shift right to open a gap */
            j--;
            shifts++;
        }
        a[j + 1] = key;
        if (trace) {
            char label[32];
            snprintf(label, sizeof label, "i=%d:", i);
            print(label, a, n);
        }
    }
    return shifts;
}

int main(void) {
    int a[] = {25, 57, 48, 37, 12, 92, 86, 33};
    int n = sizeof a / sizeof a[0];
    print("Input:", a, n);
    int s = insertionSort(a, n, 1);
    printf("Shifts: %d\n\n", s);

    int sorted[] = {1, 2, 3, 4, 5, 6, 7, 8}, reversed[] = {8, 7, 6, 5, 4, 3, 2, 1};
    printf("Already sorted input: %d shifts (best case)\n", insertionSort(sorted, 8, 0));
    printf("Reversed input:       %d shifts (worst case n(n-1)/2 = 28)\n", insertionSort(reversed, 8, 0));
    return 0;
}
