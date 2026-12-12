/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Divide and Conquer - Min-Max finding and its analysis
 * Naive scan uses 2(n-1) comparisons; divide and conquer uses about 3n/2 - 2:
 * T(n) = 2T(n/2) + 2, T(2) = 1, T(1) = 0.
 * Run: java daa_min_max.java
 */
import java.util.Random;

class daa_min_max {
    static long comparisons;

    static int[] minMaxNaive(int[] a) {
        int min = a[0], max = a[0];
        for (int i = 1; i < a.length; i++) {
            comparisons++; if (a[i] < min) min = a[i];
            comparisons++; if (a[i] > max) max = a[i];
        }
        return new int[] {min, max};
    }

    static int[] minMaxDC(int[] a, int lo, int hi) {
        if (lo == hi) return new int[] {a[lo], a[lo]};          // one element
        if (hi == lo + 1) {                                      // two elements: 1 comparison
            comparisons++;
            return a[lo] < a[hi] ? new int[] {a[lo], a[hi]} : new int[] {a[hi], a[lo]};
        }
        int mid = (lo + hi) / 2;
        int[] left = minMaxDC(a, lo, mid);
        int[] right = minMaxDC(a, mid + 1, hi);
        comparisons += 2;                                        // combine: 2 comparisons
        return new int[] {Math.min(left[0], right[0]), Math.max(left[1], right[1])};
    }

    public static void main(String[] args) {
        int[] demo = {22, 13, -5, -8, 15, 60, 17, 31, 47};
        int[] r = minMaxDC(demo, 0, demo.length - 1);
        System.out.println("Demo array: min = " + r[0] + ", max = " + r[1] + "\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %14s %14s %12s %12s %12s%n", "n", "naive comps", "D&C comps", "3n/2-2", "naive (us)", "D&C (us)");
        for (int n = 1 << 12; n <= 1 << 22; n <<= 2) {
            int[] a = rnd.ints(n).toArray();
            comparisons = 0;
            long t0 = System.nanoTime();
            minMaxNaive(a);
            long t1 = System.nanoTime();
            long cn = comparisons;
            comparisons = 0;
            long t2 = System.nanoTime();
            minMaxDC(a, 0, n - 1);
            long t3 = System.nanoTime();
            System.out.printf("%10d %14d %14d %12d %12.1f %12.1f%n", n, cn, comparisons, 3L * n / 2 - 2,
                    (t1 - t0) / 1e3, (t3 - t2) / 1e3);
        }
        System.out.println("D&C saves ~25% comparisons, though recursion overhead can make it slower in practice.");
    }
}
