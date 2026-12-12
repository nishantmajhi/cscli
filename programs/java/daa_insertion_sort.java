/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 2: Sorting Algorithms - Insertion sort and its analysis
 * Best case (sorted) O(n), worst case (reversed) O(n^2), average O(n^2).
 * Prints timings for random, sorted and reversed input of increasing size.
 * Run: java daa_insertion_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_insertion_sort {
    static void insertionSort(int[] a) {
        for (int i = 1; i < a.length; i++) {
            int key = a[i];
            int j = i - 1;
            while (j >= 0 && a[j] > key) {   // shift larger elements one place right
                a[j + 1] = a[j];
                j--;
            }
            a[j + 1] = key;                    // insert key into its place
        }
    }

    static double timeMs(int[] input) {
        int[] a = input.clone();
        long t0 = System.nanoTime();
        insertionSort(a);
        return (System.nanoTime() - t0) / 1e6;
    }

    public static void main(String[] args) {
        int[] demo = {12, 11, 13, 5, 6};
        insertionSort(demo);
        System.out.println("Sorted demo: " + Arrays.toString(demo) + "\n");

        Random rnd = new Random(42);
        timeMs(rnd.ints(4000).toArray());
        System.out.printf("%8s %14s %14s %14s%n", "n", "random (ms)", "sorted (ms)", "reversed (ms)");
        for (int n = 2000; n <= 64000; n *= 2) {
            int[] random = rnd.ints(n, 0, 1_000_000).toArray();
            int[] sorted = random.clone(); Arrays.sort(sorted);
            int[] reversed = new int[n];
            for (int i = 0; i < n; i++) reversed[i] = sorted[n - 1 - i];
            System.out.printf("%8d %14.3f %14.3f %14.3f%n", n, timeMs(random), timeMs(sorted), timeMs(reversed));
        }
    }
}
