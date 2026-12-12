/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 2: Sorting Algorithms - Selection sort and its analysis
 * Always n(n-1)/2 comparisons (Theta(n^2) in every case) but at most n-1 swaps.
 * Prints comparison counts and timings for increasing n.
 * Run: java daa_selection_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_selection_sort {
    static long comparisons, swaps;

    static void selectionSort(int[] a) {
        int n = a.length;
        for (int i = 0; i < n - 1; i++) {
            int min = i;                       // find the smallest element of a[i..n-1]
            for (int j = i + 1; j < n; j++) {
                comparisons++;
                if (a[j] < a[min]) min = j;
            }
            if (min != i) {
                int t = a[i]; a[i] = a[min]; a[min] = t;
                swaps++;
            }
        }
    }

    public static void main(String[] args) {
        int[] demo = {29, 10, 14, 37, 13};
        selectionSort(demo);
        System.out.println("Sorted demo: " + Arrays.toString(demo) + "\n");

        Random rnd = new Random(42);
        selectionSort(rnd.ints(2000).toArray()); // warm up
        System.out.printf("%8s %14s %12s %12s %12s%n", "n", "comparisons", "n(n-1)/2", "swaps", "time (ms)");
        for (int n = 1000; n <= 32000; n *= 2) {
            int[] a = rnd.ints(n, 0, 1_000_000).toArray();
            comparisons = swaps = 0;
            long t0 = System.nanoTime();
            selectionSort(a);
            long t1 = System.nanoTime();
            System.out.printf("%8d %14d %12d %12d %12.3f%n", n, comparisons, (long) n * (n - 1) / 2, swaps, (t1 - t0) / 1e6);
        }
    }
}
