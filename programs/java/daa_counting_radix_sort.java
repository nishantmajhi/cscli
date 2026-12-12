/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Sorting - linear-time (non-comparison) sorts: counting sort and radix sort
 * Counting sort is O(n + k) for keys in [0, k]; LSD radix sort is O(d (n + b)).
 * They beat the Omega(n log n) comparison-sort lower bound. Timing table compares with merge sort.
 * Run: java daa_counting_radix_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_counting_radix_sort {
    // Stable counting sort of values in [0, k]
    static int[] countingSort(int[] a, int k) {
        int[] count = new int[k + 1];
        for (int x : a) count[x]++;
        for (int i = 1; i <= k; i++) count[i] += count[i - 1];   // prefix sums = final positions
        int[] out = new int[a.length];
        for (int i = a.length - 1; i >= 0; i--) out[--count[a[i]]] = a[i]; // right-to-left keeps it stable
        return out;
    }

    // LSD radix sort for non-negative ints, base 256 (4 passes of counting sort on one byte)
    static void radixSort(int[] a) {
        int[] out = new int[a.length];
        for (int shift = 0; shift < 32; shift += 8) {
            int[] count = new int[257];
            for (int x : a) count[((x >>> shift) & 0xFF) + 1]++;
            for (int i = 0; i < 256; i++) count[i + 1] += count[i];
            for (int x : a) out[count[(x >>> shift) & 0xFF]++] = x;
            System.arraycopy(out, 0, a, 0, a.length);
        }
    }

    static void mergeSort(int[] a, int[] t, int lo, int hi) {
        if (lo >= hi) return;
        int m = (lo + hi) >>> 1;
        mergeSort(a, t, lo, m); mergeSort(a, t, m + 1, hi);
        int i = lo, j = m + 1, k = lo;
        while (i <= m && j <= hi) t[k++] = a[i] <= a[j] ? a[i++] : a[j++];
        while (i <= m) t[k++] = a[i++];
        while (j <= hi) t[k++] = a[j++];
        System.arraycopy(t, lo, a, lo, hi - lo + 1);
    }

    public static void main(String[] args) {
        int[] demo = {4, 2, 2, 8, 3, 3, 1};
        System.out.println("Counting sort: " + Arrays.toString(countingSort(demo, 9)));
        int[] demo2 = {170, 45, 75, 90, 802, 24, 2, 66};
        radixSort(demo2);
        System.out.println("Radix sort   : " + Arrays.toString(demo2) + "\n");

        Random rnd = new Random(42);
        int k = 1000;
        System.out.printf("%10s %16s %14s %14s%n", "n", "counting k=1000", "radix (ms)", "merge (ms)");
        for (int n = 1 << 16; n <= 1 << 22; n <<= 1) {
            int[] small = rnd.ints(n, 0, k + 1).toArray();
            int[] big = rnd.ints(n, 0, Integer.MAX_VALUE).toArray();
            int[] big2 = big.clone();
            long t0 = System.nanoTime(); countingSort(small, k); long t1 = System.nanoTime();
            radixSort(big); long t2 = System.nanoTime();
            mergeSort(big2, new int[n], 0, n - 1); long t3 = System.nanoTime();
            if (!Arrays.equals(big, big2)) throw new AssertionError("radix sort wrong");
            System.out.printf("%10d %13.2f ms %14.2f %14.2f%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6, (t3 - t2) / 1e6);
        }
    }
}
