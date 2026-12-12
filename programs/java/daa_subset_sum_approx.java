/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 8: NP Completeness / Approximation - Subset sum
 * EXACT-SUBSET-SUM keeps every reachable sum (list can grow as 2^n); APPROX-SUBSET-SUM
 * trims the list with parameter epsilon (CLRS 35.5): a fully polynomial-time approximation scheme.
 * Run: java daa_subset_sum_approx.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

class daa_subset_sum_approx {
    static int maxListSize;

    static List<Long> mergeLists(List<Long> a, List<Long> b) {   // merge two sorted lists, drop duplicates
        List<Long> out = new ArrayList<>(a.size() + b.size());
        int i = 0, j = 0;
        while (i < a.size() || j < b.size()) {
            long x = (j == b.size() || (i < a.size() && a.get(i) <= b.get(j))) ? a.get(i++) : b.get(j++);
            if (out.isEmpty() || out.get(out.size() - 1) != x) out.add(x);
        }
        return out;
    }

    static List<Long> trim(List<Long> L, double delta) {
        List<Long> out = new ArrayList<>();
        long last = L.get(0);
        out.add(last);
        for (int i = 1; i < L.size(); i++)
            if (L.get(i) > last * (1 + delta)) { out.add(L.get(i)); last = L.get(i); }
        return out;
    }

    // eps = 0 gives the exact algorithm
    static long subsetSum(long[] s, long t, double eps) {
        List<Long> L = new ArrayList<>(List.of(0L));
        maxListSize = 1;
        for (long x : s) {
            List<Long> shifted = new ArrayList<>();
            for (long y : L) shifted.add(y + x);
            L = mergeLists(L, shifted);
            if (eps > 0) L = trim(L, eps / (2.0 * s.length));
            L.removeIf(y -> y > t);
            maxListSize = Math.max(maxListSize, L.size());
        }
        return L.get(L.size() - 1);
    }

    public static void main(String[] args) {
        long[] s = {104, 102, 201, 101};
        System.out.println("S = {104, 102, 201, 101}, t = 308");
        System.out.println("  exact  : " + subsetSum(s, 308, 0) + " (optimal 307)");
        System.out.println("  approx : " + subsetSum(s, 308, 0.40) + " (CLRS: 302 with eps = 0.40)\n");

        Random rnd = new Random(42);
        System.out.printf("%4s %14s %10s %12s %14s %10s %12s%n", "n", "exact sum", "max |L|", "exact (ms)", "approx eps=.1", "max |L|", "approx (ms)");
        for (int n = 10; n <= 22; n += 2) {
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = 1_000_000 + rnd.nextInt(1_000_000_000);
            long t = 0;
            for (long x : a) t += x;
            t = t / 2;
            long t0 = System.nanoTime(); long e = subsetSum(a, t, 0); int le = maxListSize;
            long t1 = System.nanoTime(); long ap = subsetSum(a, t, 0.1); int la = maxListSize;
            long t2 = System.nanoTime();
            System.out.printf("%4d %14d %10d %12.2f %14d %10d %12.2f%n", n, e, le, (t1 - t0) / 1e6, ap, la, (t2 - t1) / 1e6);
        }
        System.out.println("The exact list doubles with each element; the trimmed list stays small, within (1+eps) of optimal.");
    }
}
