/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Divide and Conquer - Binary search and its analysis
 * Recursive and iterative binary search on a sorted array. T(n) = T(n/2) + 1 = O(log n).
 * Prints comparisons and average time per search for increasing n.
 * Run: java daa_binary_search.java
 */
import java.util.Random;

class daa_binary_search {
    static long comparisons;

    static int binarySearchRecursive(int[] a, int key, int lo, int hi) {
        if (lo > hi) return -1;
        int mid = lo + (hi - lo) / 2;   // avoids overflow of (lo + hi)
        comparisons++;
        if (a[mid] == key) return mid;
        if (key < a[mid]) return binarySearchRecursive(a, key, lo, mid - 1);
        return binarySearchRecursive(a, key, mid + 1, hi);
    }

    static int binarySearchIterative(int[] a, int key) {
        int lo = 0, hi = a.length - 1;
        while (lo <= hi) {
            int mid = lo + (hi - lo) / 2;
            comparisons++;
            if (a[mid] == key) return mid;
            if (key < a[mid]) hi = mid - 1; else lo = mid + 1;
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] demo = {3, 8, 15, 23, 42, 57, 61, 79, 88, 95};
        System.out.println("Recursive: 57 found at index " + binarySearchRecursive(demo, 57, 0, demo.length - 1));
        System.out.println("Iterative: 10 found at index " + binarySearchIterative(demo, 10) + " (not present)\n");

        Random rnd = new Random(42);
        System.out.printf("%12s %16s %10s %14s%n", "n", "worst comps", "ceil lg n", "avg time (ns)");
        for (int n = 1 << 10; n <= 1 << 24; n <<= 2) {
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = 2 * i;   // sorted, even numbers
            comparisons = 0;
            binarySearchIterative(a, -1);               // absent key -> worst case
            long worst = comparisons;
            int trials = 100000;
            long t0 = System.nanoTime();
            for (int t = 0; t < trials; t++) binarySearchIterative(a, 2 * rnd.nextInt(n));
            long t1 = System.nanoTime();
            System.out.printf("%12d %16d %10d %14.1f%n", n, worst,
                    (int) Math.ceil(Math.log(n) / Math.log(2)), (double) (t1 - t0) / trials);
        }
        System.out.println("Comparisons grow by 2 each time n grows 4x: O(log n).");
    }
}
