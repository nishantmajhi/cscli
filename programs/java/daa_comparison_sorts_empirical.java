/* Course: CSC325 Design and Analysis of Algorithms
 * Lab: Empirical analysis of comparison sorting algorithms
 * Times bubble, selection, insertion, merge, quick and heap sort on the same random
 * arrays of increasing size, showing O(n^2) vs O(n log n) growth side by side.
 * Run: java daa_comparison_sorts_empirical.java
 */
import java.util.Arrays;
import java.util.List;
import java.util.Random;
import java.util.function.Consumer;

class daa_comparison_sorts_empirical {
    static void bubble(int[] a) {
        for (int i = 0; i < a.length - 1; i++)
            for (int j = 0; j < a.length - 1 - i; j++)
                if (a[j] > a[j + 1]) { int t = a[j]; a[j] = a[j + 1]; a[j + 1] = t; }
    }

    static void selection(int[] a) {
        for (int i = 0; i < a.length - 1; i++) {
            int m = i;
            for (int j = i + 1; j < a.length; j++) if (a[j] < a[m]) m = j;
            int t = a[i]; a[i] = a[m]; a[m] = t;
        }
    }

    static void insertion(int[] a) {
        for (int i = 1; i < a.length; i++) {
            int k = a[i], j = i - 1;
            while (j >= 0 && a[j] > k) a[j + 1] = a[j--];
            a[j + 1] = k;
        }
    }

    static void merge(int[] a) { mergeSort(a, new int[a.length], 0, a.length - 1); }

    static void mergeSort(int[] a, int[] tmp, int lo, int hi) {
        if (lo >= hi) return;
        int mid = (lo + hi) >>> 1;
        mergeSort(a, tmp, lo, mid);
        mergeSort(a, tmp, mid + 1, hi);
        int i = lo, j = mid + 1, k = lo;
        while (i <= mid && j <= hi) tmp[k++] = a[i] <= a[j] ? a[i++] : a[j++];
        while (i <= mid) tmp[k++] = a[i++];
        while (j <= hi) tmp[k++] = a[j++];
        System.arraycopy(tmp, lo, a, lo, hi - lo + 1);
    }

    static void quick(int[] a) { quickSort(a, 0, a.length - 1); }

    static void quickSort(int[] a, int lo, int hi) {
        if (lo >= hi) return;
        int p = a[hi], i = lo - 1;               // Lomuto partition
        for (int j = lo; j < hi; j++)
            if (a[j] <= p) { i++; int t = a[i]; a[i] = a[j]; a[j] = t; }
        int t = a[i + 1]; a[i + 1] = a[hi]; a[hi] = t;
        quickSort(a, lo, i);
        quickSort(a, i + 2, hi);
    }

    static void heap(int[] a) {
        int n = a.length;
        for (int i = n / 2 - 1; i >= 0; i--) sift(a, n, i);
        for (int end = n - 1; end > 0; end--) {
            int t = a[0]; a[0] = a[end]; a[end] = t;
            sift(a, end, 0);
        }
    }

    static void sift(int[] a, int n, int i) {
        while (true) {
            int l = 2 * i + 1, r = l + 1, big = i;
            if (l < n && a[l] > a[big]) big = l;
            if (r < n && a[r] > a[big]) big = r;
            if (big == i) return;
            int t = a[i]; a[i] = a[big]; a[big] = t;
            i = big;
        }
    }

    public static void main(String[] args) {
        String[] names = {"bubble", "selection", "insertion", "merge", "quick", "heap"};
        List<Consumer<int[]>> sorts = List.of(
            daa_comparison_sorts_empirical::bubble, daa_comparison_sorts_empirical::selection,
            daa_comparison_sorts_empirical::insertion, daa_comparison_sorts_empirical::merge,
            daa_comparison_sorts_empirical::quick, daa_comparison_sorts_empirical::heap);
        Random rnd = new Random(42);
        for (Consumer<int[]> s : sorts) s.accept(rnd.ints(3000).toArray()); // warm up

        System.out.printf("%8s", "n");
        for (String nm : names) System.out.printf("%12s", nm);
        System.out.println("   (times in ms, random input)");
        for (int n = 1000; n <= 16000; n *= 2) {
            int[] data = rnd.ints(n, 0, 1_000_000).toArray();
            int[] expected = data.clone();
            Arrays.sort(expected);
            System.out.printf("%8d", n);
            for (Consumer<int[]> s : sorts) {
                int[] a = data.clone();
                long t0 = System.nanoTime();
                s.accept(a);
                long t1 = System.nanoTime();
                if (!Arrays.equals(a, expected)) throw new AssertionError("sort failed");
                System.out.printf("%12.3f", (t1 - t0) / 1e6);
            }
            System.out.println();
        }
    }
}
