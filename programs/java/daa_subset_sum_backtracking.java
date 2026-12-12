/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 6: Backtracking - Subset-sum problem
 * Explores the include/exclude state-space tree, pruning when the partial sum exceeds
 * the target or the remaining items cannot reach it. Worst case O(2^n).
 * Run: java daa_subset_sum_backtracking.java
 */
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Random;

class daa_subset_sum_backtracking {
    static int[] w;
    static int target;
    static long nodes;
    static List<List<Integer>> found = new ArrayList<>();
    static boolean stopAtFirst;

    // w sorted ascending; remaining = sum of w[i..]
    static boolean search(int i, int sum, int remaining, List<Integer> chosen) {
        nodes++;
        if (sum == target) { found.add(new ArrayList<>(chosen)); return stopAtFirst; }
        if (i == w.length || sum + w[i] > target || sum + remaining < target) return false; // prune
        chosen.add(w[i]);
        if (search(i + 1, sum + w[i], remaining - w[i], chosen)) return true;   // include w[i]
        chosen.remove(chosen.size() - 1);
        return search(i + 1, sum, remaining - w[i], chosen);                    // exclude w[i]
    }

    static void run(int[] set, int t, boolean first) {
        w = set.clone();
        Arrays.sort(w);
        target = t;
        nodes = 0;
        found.clear();
        stopAtFirst = first;
        search(0, 0, Arrays.stream(w).sum(), new ArrayList<>());
    }

    public static void main(String[] args) {
        int[] set = {5, 10, 12, 13, 15, 18};
        run(set, 30, false);
        System.out.println("Set " + Arrays.toString(set) + ", target 30. All subsets:");
        for (List<Integer> s : found) System.out.println("  " + s);
        System.out.println("Nodes visited: " + nodes + " (full tree has " + ((1 << (set.length + 1)) - 1) + ")\n");

        Random rnd = new Random(42);
        System.out.println("Unreachable target (forces a full search) - exponential growth:");
        System.out.printf("%4s %14s %12s%n", "n", "nodes", "time (ms)");
        for (int n = 10; n <= 26; n += 2) {
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = 2 * (1 + rnd.nextInt(1000));  // all even
            int t = Arrays.stream(a).sum() / 2 | 1;                          // odd target: impossible
            long t0 = System.nanoTime();
            run(a, t, true);
            long t1 = System.nanoTime();
            System.out.printf("%4d %14d %12.2f%n", n, nodes, (t1 - t0) / 1e6);
        }
    }
}
