/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Dynamic Programming - Travelling salesman problem (Held-Karp)
 * g(S, j) = min over i in S of g(S - {j}, i) + d(i, j); O(n^2 2^n) instead of O(n!).
 * Prints the optimal tour for a sample and times DP vs brute force for growing n.
 * Run: java daa_tsp_dp.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_tsp_dp {
    static final int INF = Integer.MAX_VALUE / 2;

    static int heldKarp(int[][] d, int[] tourOut) {
        int n = d.length, full = 1 << n;
        int[][] g = new int[full][n], parent = new int[full][n];
        for (int[] row : g) Arrays.fill(row, INF);
        g[1][0] = 0;                                   // start at city 0, visited set {0}
        for (int S = 1; S < full; S += 2)              // only sets containing city 0
            for (int j = 0; j < n; j++) {
                if (g[S][j] >= INF || (S & (1 << j)) == 0) continue;
                for (int k = 0; k < n; k++) {
                    if ((S & (1 << k)) != 0) continue;
                    int T = S | (1 << k), c = g[S][j] + d[j][k];
                    if (c < g[T][k]) { g[T][k] = c; parent[T][k] = j; }
                }
            }
        int best = INF, last = -1;
        for (int j = 1; j < n; j++)
            if (g[full - 1][j] + d[j][0] < best) { best = g[full - 1][j] + d[j][0]; last = j; }
        if (tourOut != null) {                         // walk the parent pointers back
            int S = full - 1;
            for (int pos = n - 1; pos >= 1; pos--) {
                tourOut[pos] = last;
                int p = parent[S][last];
                S &= ~(1 << last);
                last = p;
            }
            tourOut[0] = 0;
        }
        return best;
    }

    static int bruteForce(int[][] d, int[] perm, int k, int cost, int best) {
        int n = d.length;
        if (k == n) return Math.min(best, cost + d[perm[n - 1]][0]);
        for (int i = k; i < n; i++) {
            int t = perm[k]; perm[k] = perm[i]; perm[i] = t;
            int c = cost + d[perm[k - 1]][perm[k]];
            best = bruteForce(d, perm, k + 1, c, best);   // no pruning: tries all (n-1)! tours
            t = perm[k]; perm[k] = perm[i]; perm[i] = t;
        }
        return best;
    }

    public static void main(String[] args) {
        int[][] d = {{0, 10, 15, 20}, {5, 0, 9, 10}, {6, 13, 0, 12}, {8, 8, 9, 0}};  // Horowitz-Sahni example
        int[] tour = new int[d.length];
        System.out.println("Optimal tour cost = " + heldKarp(d, tour) + " (expected 35)");
        System.out.println("Tour: " + Arrays.toString(tour) + " -> back to 0\n");

        Random rnd = new Random(42);
        System.out.printf("%4s %14s %16s %8s%n", "n", "Held-Karp(ms)", "brute force(ms)", "equal");
        for (int n = 4; n <= 18; n += 2) {
            int[][] m = new int[n][n];
            for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) m[i][j] = i == j ? 0 : 1 + rnd.nextInt(100);
            long t0 = System.nanoTime();
            int a = heldKarp(m, null);
            long t1 = System.nanoTime();
            String bf = "skipped", eq = "-";
            if (n <= 12) {
                int[] perm = new int[n];
                for (int i = 0; i < n; i++) perm[i] = i;
                int b = bruteForce(m, perm, 1, 0, INF);
                bf = String.format("%.2f", (System.nanoTime() - t1) / 1e6);
                eq = String.valueOf(a == b);
            }
            System.out.printf("%4d %14.2f %16s %8s%n", n, (t1 - t0) / 1e6, bf, eq);
        }
        System.out.println("Brute force grows by a factor ~n per city ((n-1)!); Held-Karp ~2x per city (n^2 2^n), still exponential.");
    }
}
