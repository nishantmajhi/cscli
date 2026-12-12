/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 2: Searching Algorithms - Sequential (linear) search and its analysis
 * Measures best, average and worst case comparisons and time for increasing n.
 * Best O(1), average (n+1)/2 = O(n), worst n = O(n).
 * Run: java daa_sequential_search.java
 */
import java.util.Random;

class daa_sequential_search {
    static long comparisons;

    static int sequentialSearch(int[] a, int key) {
        for (int i = 0; i < a.length; i++) {
            comparisons++;
            if (a[i] == key) return i;
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] demo = {42, 7, 19, 3, 88, 25};
        System.out.println("Search 88 in {42,7,19,3,88,25} -> index " + sequentialSearch(demo, 88));
        System.out.println("Search 50 -> index " + sequentialSearch(demo, 50) + " (not found)\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %8s %12s %12s %14s%n", "n", "best", "avg comps", "worst", "avg time (us)");
        for (int n = 10000; n <= 640000; n *= 2) {
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = i; // distinct values
            comparisons = 0; sequentialSearch(a, 0); long best = comparisons;
            comparisons = 0; sequentialSearch(a, -1); long worst = comparisons;
            int trials = 200;
            comparisons = 0;
            long t0 = System.nanoTime();
            for (int t = 0; t < trials; t++) sequentialSearch(a, rnd.nextInt(n));
            long t1 = System.nanoTime();
            System.out.printf("%10d %8d %12d %12d %14.2f%n", n, best, comparisons / trials, worst, (t1 - t0) / 1e3 / trials);
        }
    }
}
