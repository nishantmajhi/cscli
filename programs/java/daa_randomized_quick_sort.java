/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Divide and Conquer - Randomized quick sort and its analysis
 * Picking a random pivot makes the expected running time O(n log n) for EVERY input,
 * including the sorted input that is the worst case of deterministic quick sort.
 * Run: java daa_randomized_quick_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_randomized_quick_sort {
    static final Random RNG = new Random(7);
    static long comparisons;

    static int partition(int[] a, int lo, int hi) {
        int pivot = a[hi], i = lo - 1;
        for (int j = lo; j < hi; j++) {
            comparisons++;
            if (a[j] <= pivot) { i++; int t = a[i]; a[i] = a[j]; a[j] = t; }
        }
        int t = a[i + 1]; a[i + 1] = a[hi]; a[hi] = t;
        return i + 1;
    }

    static int randomizedPartition(int[] a, int lo, int hi, boolean randomized) {
        if (randomized) {
            int r = lo + RNG.nextInt(hi - lo + 1);     // random pivot moved to the end
            int t = a[r]; a[r] = a[hi]; a[hi] = t;
        }
        return partition(a, lo, hi);
    }

    static void quickSort(int[] a, int lo, int hi, boolean randomized) {
        while (lo < hi) {
            int p = randomizedPartition(a, lo, hi, randomized);
            if (p - lo < hi - p) { quickSort(a, lo, p - 1, randomized); lo = p + 1; }
            else { quickSort(a, p + 1, hi, randomized); hi = p - 1; }
        }
    }

    public static void main(String[] args) {
        int[] demo = {9, 4, 7, 1, 8, 2, 6, 3, 5};
        quickSort(demo, 0, demo.length - 1, true);
        System.out.println("Sorted demo: " + Arrays.toString(demo) + "\n");

        System.out.println("Input already sorted (worst case for the deterministic version):");
        System.out.printf("%8s %18s %12s %18s %12s%n", "n", "determ. comps", "determ.(ms)", "randomized comps", "rand.(ms)");
        for (int n = 1000; n <= 32000; n *= 2) {
            int[] s1 = new int[n];
            for (int i = 0; i < n; i++) s1[i] = i;
            int[] s2 = s1.clone();
            comparisons = 0;
            long t0 = System.nanoTime(); quickSort(s1, 0, n - 1, false); long t1 = System.nanoTime();
            long cd = comparisons;
            comparisons = 0;
            long t2 = System.nanoTime(); quickSort(s2, 0, n - 1, true); long t3 = System.nanoTime();
            System.out.printf("%8d %18d %12.3f %18d %12.3f%n", n, cd, (t1 - t0) / 1e6, comparisons, (t3 - t2) / 1e6);
        }
        System.out.println("Expected comparisons of randomized quick sort: 2n ln n = 1.39 n lg n.");
    }
}
