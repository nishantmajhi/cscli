/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 4: Greedy Algorithms - Activity selection (elements of the greedy strategy)
 * Always pick the compatible activity that finishes first: optimal, O(n log n) with sorting.
 * Run: java daa_activity_selection.java
 */
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.Random;

class daa_activity_selection {
    record Activity(int id, int start, int finish) {}

    static List<Activity> select(Activity[] acts) {
        Activity[] a = acts.clone();
        Arrays.sort(a, Comparator.comparingInt(Activity::finish)); // greedy choice: earliest finish
        List<Activity> chosen = new ArrayList<>();
        int lastFinish = Integer.MIN_VALUE;
        for (Activity x : a) {
            if (x.start() >= lastFinish) {   // compatible with the last chosen one
                chosen.add(x);
                lastFinish = x.finish();
            }
        }
        return chosen;
    }

    public static void main(String[] args) {
        int[] s = {1, 3, 0, 5, 3, 5, 6, 8, 8, 2, 12};
        int[] f = {4, 5, 6, 7, 9, 9, 10, 11, 12, 14, 16};
        Activity[] acts = new Activity[s.length];
        for (int i = 0; i < s.length; i++) acts[i] = new Activity(i + 1, s[i], f[i]);
        System.out.print("Selected activities:");
        for (Activity a : select(acts)) System.out.printf(" a%d[%d,%d)", a.id(), a.start(), a.finish());
        System.out.println("\n(expected a1 a4 a8 a11)\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %12s %12s%n", "n", "selected", "time (ms)");
        for (int n = 1 << 14; n <= 1 << 21; n <<= 1) {
            Activity[] in = new Activity[n];
            for (int i = 0; i < n; i++) {
                int st = rnd.nextInt(10 * n);
                in[i] = new Activity(i, st, st + 1 + rnd.nextInt(100));
            }
            long t0 = System.nanoTime();
            int k = select(in).size();
            long t1 = System.nanoTime();
            System.out.printf("%10d %12d %12.2f%n", n, k, (t1 - t0) / 1e6);
        }
    }
}
