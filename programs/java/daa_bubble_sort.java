/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 2: Sorting Algorithms - Bubble sort and its analysis
 * Bubble sort with the early-exit flag: best case O(n) (sorted), worst/average O(n^2).
 * Prints an empirical timing table for random, sorted and reversed inputs.
 * Run: java daa_bubble_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_bubble_sort {
    static void bubbleSort(int[] a) {
        int n = a.length;
        for (int pass = 0; pass < n - 1; pass++) {
            boolean swapped = false;
            for (int j = 0; j < n - 1 - pass; j++) {   // largest element bubbles to the end
                if (a[j] > a[j + 1]) {
                    int t = a[j]; a[j] = a[j + 1]; a[j + 1] = t;
                    swapped = true;
                }
            }
            if (!swapped) break;                         // already sorted
        }
    }

    static double timeMs(int[] input) {
        int[] a = input.clone();
        long t0 = System.nanoTime();
        bubbleSort(a);
        long t1 = System.nanoTime();
        return (t1 - t0) / 1e6;
    }

    public static void main(String[] args) {
        int[] demo = {64, 34, 25, 12, 22, 11, 90};
        bubbleSort(demo);
        System.out.println("Sorted demo: " + Arrays.toString(demo) + "\n");

        Random rnd = new Random(42);
        timeMs(rnd.ints(2000).toArray()); // warm up
        System.out.printf("%8s %14s %14s %14s%n", "n", "random (ms)", "sorted (ms)", "reversed (ms)");
        for (int n = 1000; n <= 16000; n *= 2) {
            int[] random = rnd.ints(n, 0, 1_000_000).toArray();
            int[] sorted = random.clone(); Arrays.sort(sorted);
            int[] reversed = new int[n];
            for (int i = 0; i < n; i++) reversed[i] = sorted[n - 1 - i];
            System.out.printf("%8d %14.3f %14.3f %14.3f%n", n, timeMs(random), timeMs(sorted), timeMs(reversed));
        }
        System.out.println("Doubling n roughly quadruples random/reversed time (O(n^2)); sorted is O(n).");
    }
}
