/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 6: Backtracking - Zero-one knapsack problem
 * Depth-first include/exclude search with a fractional-knapsack upper bound to prune
 * hopeless branches. Compared with the DP answer and timed for growing n.
 * Run: java daa_knapsack_01_backtracking.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_knapsack_01_backtracking {
    static int[] wt, val;   // sorted by value/weight descending
    static int cap, best;
    static boolean[] take, bestTake;
    static long nodes;

    // Upper bound: greedy fractional fill of the remaining capacity
    static double bound(int i, int weight, int value) {
        double b = value;
        int w = weight;
        for (; i < wt.length && w + wt[i] <= cap; i++) { w += wt[i]; b += val[i]; }
        if (i < wt.length) b += (double) (cap - w) * val[i] / wt[i];
        return b;
    }

    static void search(int i, int weight, int value) {
        nodes++;
        if (value > best) { best = value; bestTake = take.clone(); }
        if (i == wt.length || bound(i, weight, value) <= best) return;    // prune
        if (weight + wt[i] <= cap) {
            take[i] = true;
            search(i + 1, weight + wt[i], value + val[i]);
            take[i] = false;
        }
        search(i + 1, weight, value);
    }

    static int solve(int[] w, int[] v, int c) {
        Integer[] idx = new Integer[w.length];
        for (int i = 0; i < idx.length; i++) idx[i] = i;
        Arrays.sort(idx, (a, b) -> Double.compare((double) v[b] / w[b], (double) v[a] / w[a]));
        wt = new int[w.length]; val = new int[w.length];
        for (int i = 0; i < idx.length; i++) { wt[i] = w[idx[i]]; val[i] = v[idx[i]]; }
        cap = c; best = 0; nodes = 0;
        take = new boolean[w.length]; bestTake = take.clone();
        search(0, 0, 0);
        return best;
    }

    static int dp(int[] w, int[] v, int c) {
        int[] f = new int[c + 1];
        for (int i = 0; i < w.length; i++) for (int x = c; x >= w[i]; x--) f[x] = Math.max(f[x], f[x - w[i]] + v[i]);
        return f[c];
    }

    public static void main(String[] args) {
        int[] w = {2, 3, 4, 5}, v = {3, 4, 5, 6};
        System.out.println("Weights " + Arrays.toString(w) + ", values " + Arrays.toString(v) + ", capacity 5");
        int b = solve(w, v, 5);
        System.out.print("Best value = " + b + " (expected 7), items taken (w,v):");
        for (int i = 0; i < wt.length; i++) if (bestTake[i]) System.out.print(" (" + wt[i] + "," + val[i] + ")");
        System.out.println("\n");

        Random rnd = new Random(42);
        System.out.printf("%4s %10s %10s %12s %12s%n", "n", "best", "DP check", "nodes", "time (ms)");
        for (int n = 10; n <= 60; n += 10) {
            int[] ww = new int[n], vv = new int[n];
            for (int i = 0; i < n; i++) { ww[i] = 10 + rnd.nextInt(90); vv[i] = ww[i] + rnd.nextInt(10); } // hard: v ~ w
            int c = Arrays.stream(ww).sum() / 2;
            long t0 = System.nanoTime();
            int r = solve(ww, vv, c);
            long t1 = System.nanoTime();
            System.out.printf("%4d %10d %10d %12d %12.2f%n", n, r, dp(ww, vv, c), nodes, (t1 - t0) / 1e6);
        }
    }
}
