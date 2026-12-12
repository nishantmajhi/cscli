/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Divide and Conquer - Merge sort and its analysis
 * T(n) = 2T(n/2) + Theta(n) = Theta(n log n) in all cases; needs O(n) extra space.
 * Prints timings and time/(n lg n) ratio for increasing n.
 * Run: java daa_merge_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_merge_sort {
    static void mergeSort(int[] a, int lo, int hi, int[] tmp) {
        if (lo >= hi) return;
        int mid = lo + (hi - lo) / 2;
        mergeSort(a, lo, mid, tmp);        // divide: sort left half
        mergeSort(a, mid + 1, hi, tmp);    //         sort right half
        merge(a, lo, mid, hi, tmp);        // combine
    }

    static void merge(int[] a, int lo, int mid, int hi, int[] tmp) {
        int i = lo, j = mid + 1, k = lo;
        while (i <= mid && j <= hi) tmp[k++] = (a[i] <= a[j]) ? a[i++] : a[j++]; // <= keeps it stable
        while (i <= mid) tmp[k++] = a[i++];
        while (j <= hi) tmp[k++] = a[j++];
        for (k = lo; k <= hi; k++) a[k] = tmp[k];
    }

    static void sort(int[] a) { mergeSort(a, 0, a.length - 1, new int[a.length]); }

    public static void main(String[] args) {
        int[] demo = {38, 27, 43, 3, 9, 82, 10};
        sort(demo);
        System.out.println("Sorted demo: " + Arrays.toString(demo) + "\n");

        Random rnd = new Random(42);
        sort(rnd.ints(100000).toArray()); // warm up
        System.out.printf("%10s %12s %12s %12s %18s%n", "n", "random(ms)", "sorted(ms)", "reverse(ms)", "ns / (n lg n)");
        for (int n = 1 << 14; n <= 1 << 22; n <<= 1) {
            int[] r = rnd.ints(n).toArray();
            int[] s = r.clone(); Arrays.sort(s);
            int[] v = new int[n];
            for (int i = 0; i < n; i++) v[i] = s[n - 1 - i];
            long t0 = System.nanoTime(); sort(r); long t1 = System.nanoTime();
            sort(s); long t2 = System.nanoTime();
            sort(v); long t3 = System.nanoTime();
            double nlgn = n * (Math.log(n) / Math.log(2));
            System.out.printf("%10d %12.2f %12.2f %12.2f %18.3f%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6, (t3 - t2) / 1e6, (t1 - t0) / nlgn);
        }
        System.out.println("The last column stays roughly constant => Theta(n log n).");
    }
}
