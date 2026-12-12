/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Order Statistics - selection in worst-case linear time (median of medians)
 * Groups of 5, recursive median of medians as pivot: T(n) <= T(n/5) + T(7n/10 + 6) + O(n) = O(n).
 * Compared with randomized select on the same data.
 * Run: java daa_median_of_medians.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_median_of_medians {
    // i-th smallest (0-based) of a[lo..hi], worst-case O(n)
    static int select(int[] a, int lo, int hi, int i) {
        while (true) {
            int n = hi - lo + 1;
            if (n <= 5) {
                insertionSort(a, lo, hi);
                return a[lo + i];
            }
            // 1-2. median of every group of 5, moved to the front of the range
            int m = 0;
            for (int g = lo; g <= hi; g += 5) {
                int gHi = Math.min(g + 4, hi);
                insertionSort(a, g, gHi);
                swap(a, lo + m, (g + gHi) / 2);
                m++;
            }
            // 3. recursively find the median of the medians
            int pivot = select(a, lo, lo + m - 1, (m - 1) / 2);
            // 4. partition around it (three-way, so duplicates are handled)
            int lt = lo, gt = hi, k = lo;
            while (k <= gt) {
                if (a[k] < pivot) swap(a, lt++, k++);
                else if (a[k] > pivot) swap(a, k, gt--);
                else k++;
            }
            // 5. recurse into the side that contains rank i
            if (i < lt - lo) hi = lt - 1;
            else if (i <= gt - lo) return pivot;
            else { i -= gt - lo + 1; lo = gt + 1; }
        }
    }

    static void insertionSort(int[] a, int lo, int hi) {
        for (int i = lo + 1; i <= hi; i++) {
            int key = a[i], j = i - 1;
            while (j >= lo && a[j] > key) a[j + 1] = a[j--];
            a[j + 1] = key;
        }
    }

    static void swap(int[] a, int i, int j) { int t = a[i]; a[i] = a[j]; a[j] = t; }

    static final Random RNG = new Random(3);

    static int randomizedSelect(int[] a, int lo, int hi, int i) {
        while (lo < hi) {
            swap(a, lo + RNG.nextInt(hi - lo + 1), hi);
            int p = a[hi], s = lo;
            for (int j = lo; j < hi; j++) if (a[j] < p) swap(a, s++, j);
            swap(a, s, hi);
            int k = s - lo;
            if (i == k) return a[s];
            if (i < k) hi = s - 1; else { i -= k + 1; lo = s + 1; }
        }
        return a[lo];
    }

    public static void main(String[] args) {
        int[] demo = {12, 3, 5, 7, 4, 19, 26, 23, 1, 8, 15};
        int[] sorted = demo.clone(); Arrays.sort(sorted);
        System.out.println("Array  : " + Arrays.toString(demo));
        System.out.println("Sorted : " + Arrays.toString(sorted));
        System.out.println("Median (6th smallest) by median-of-medians = " + select(demo.clone(), 0, demo.length - 1, 5));

        Random rnd = new Random(42);
        System.out.printf("%n%10s %18s %18s %10s%n", "n", "MoM select (ms)", "random select(ms)", "agree");
        for (int n = 1 << 16; n <= 1 << 22; n <<= 1) {
            int[] a = rnd.ints(n).toArray();
            int[] b = a.clone();
            long t0 = System.nanoTime();
            int x = select(a, 0, n - 1, n / 2);
            long t1 = System.nanoTime();
            int y = randomizedSelect(b, 0, n - 1, n / 2);
            long t2 = System.nanoTime();
            System.out.printf("%10d %18.2f %18.2f %10s%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6, x == y);
        }
        System.out.println("Both are linear; median of medians has a larger constant but a worst-case guarantee.");
    }
}
