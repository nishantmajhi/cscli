/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Order Statistics - selection in expected linear time (Randomized-Select)
 * Finds the i-th smallest element using a random-pivot partition and recursing
 * into ONE side only: expected O(n). Compared with sorting (O(n log n)).
 * Run: java daa_randomized_select.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_randomized_select {
    static final Random RNG = new Random(1);

    static int randomizedPartition(int[] a, int lo, int hi) {
        int r = lo + RNG.nextInt(hi - lo + 1);
        int t = a[r]; a[r] = a[hi]; a[hi] = t;
        int pivot = a[hi], i = lo - 1;
        for (int j = lo; j < hi; j++)
            if (a[j] <= pivot) { i++; t = a[i]; a[i] = a[j]; a[j] = t; }
        t = a[i + 1]; a[i + 1] = a[hi]; a[hi] = t;
        return i + 1;
    }

    // Returns the i-th smallest (i = 1 .. n) element of a[lo..hi]
    static int randomizedSelect(int[] a, int lo, int hi, int i) {
        while (true) {
            if (lo == hi) return a[lo];
            int q = randomizedPartition(a, lo, hi);
            int k = q - lo + 1;                 // rank of the pivot within a[lo..hi]
            if (i == k) return a[q];
            if (i < k) hi = q - 1;
            else { lo = q + 1; i -= k; }
        }
    }

    public static void main(String[] args) {
        int[] demo = {7, 10, 4, 3, 20, 15};
        System.out.println("Array " + Arrays.toString(demo));
        for (int i = 1; i <= demo.length; i++)
            System.out.println("  " + i + "-th smallest = " + randomizedSelect(demo.clone(), 0, demo.length - 1, i));

        Random rnd = new Random(42);
        System.out.printf("%n%10s %16s %16s %10s%n", "n", "select median(ms)", "sort+index (ms)", "correct");
        for (int n = 1 << 16; n <= 1 << 23; n <<= 1) {
            int[] a = rnd.ints(n).toArray();
            int[] b = a.clone();
            long t0 = System.nanoTime();
            int med = randomizedSelect(a, 0, n - 1, n / 2);
            long t1 = System.nanoTime();
            Arrays.sort(b);
            long t2 = System.nanoTime();
            System.out.printf("%10d %16.2f %16.2f %10s%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6, med == b[n / 2 - 1]);
        }
        System.out.println("Selection time doubles with n (linear); sorting grows a little faster.");
    }
}
