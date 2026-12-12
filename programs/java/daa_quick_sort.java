/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Divide and Conquer - Quick sort: best, worst and average case analysis
 * Deterministic quick sort (last element as pivot, Lomuto partition).
 * Random input -> O(n log n); already sorted input -> worst case O(n^2).
 * Run: java daa_quick_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_quick_sort {
    static long comparisons;

    static int partition(int[] a, int lo, int hi) {
        int pivot = a[hi];
        int i = lo - 1;
        for (int j = lo; j < hi; j++) {
            comparisons++;
            if (a[j] <= pivot) {
                i++;
                int t = a[i]; a[i] = a[j]; a[j] = t;
            }
        }
        int t = a[i + 1]; a[i + 1] = a[hi]; a[hi] = t;
        return i + 1;   // final position of the pivot
    }

    // Recurse on the smaller side, loop on the larger: stack depth stays O(log n)
    // even in the worst case, so sorted input does not overflow the stack.
    static void quickSort(int[] a, int lo, int hi) {
        while (lo < hi) {
            int p = partition(a, lo, hi);
            if (p - lo < hi - p) { quickSort(a, lo, p - 1); lo = p + 1; }
            else { quickSort(a, p + 1, hi); hi = p - 1; }
        }
    }

    public static void main(String[] args) {
        int[] demo = {10, 80, 30, 90, 40, 50, 70};
        quickSort(demo, 0, demo.length - 1);
        System.out.println("Sorted demo: " + Arrays.toString(demo) + "\n");

        Random rnd = new Random(42);
        System.out.printf("%8s %16s %12s %16s %12s%n", "n", "random comps", "random(ms)", "sorted comps", "sorted(ms)");
        for (int n = 1000; n <= 32000; n *= 2) {
            int[] r = rnd.ints(n, 0, Integer.MAX_VALUE).toArray();
            int[] s = r.clone(); Arrays.sort(s);
            comparisons = 0;
            long t0 = System.nanoTime(); quickSort(r, 0, n - 1); long t1 = System.nanoTime();
            long cr = comparisons;
            comparisons = 0;
            long t2 = System.nanoTime(); quickSort(s, 0, n - 1); long t3 = System.nanoTime();
            System.out.printf("%8d %16d %12.3f %16d %12.3f%n", n, cr, (t1 - t0) / 1e6, comparisons, (t3 - t2) / 1e6);
        }
        System.out.println("Random: about 1.39 n lg n comparisons. Sorted: n(n-1)/2 comparisons (worst case).");
    }
}
