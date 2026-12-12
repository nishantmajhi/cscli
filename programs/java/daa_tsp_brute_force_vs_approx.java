/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 8: NP Completeness / Approximation - Travelling salesman problem
 * Exact brute force over (n-1)! tours vs the MST-based 2-approximation (APPROX-TSP-TOUR:
 * preorder walk of Prim's MST) for Euclidean points, showing time growth and tour quality.
 * Run: java daa_tsp_brute_force_vs_approx.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

class daa_tsp_brute_force_vs_approx {
    static double[][] d;
    static double best;

    static void permute(int[] p, int k, double cost) {
        int n = p.length;
        if (k == n) { best = Math.min(best, cost + d[p[n - 1]][p[0]]); return; }
        for (int i = k; i < n; i++) {
            int t = p[k]; p[k] = p[i]; p[i] = t;
            permute(p, k + 1, cost + d[p[k - 1]][p[k]]);
            t = p[k]; p[k] = p[i]; p[i] = t;
        }
    }

    static double exact(int n) {
        int[] p = new int[n];
        for (int i = 0; i < n; i++) p[i] = i;
        best = Double.MAX_VALUE;
        permute(p, 1, 0);       // fix city 0 first: (n-1)! tours
        return best;
    }

    static double approx(int n, List<Integer> tourOut) {
        int[] parent = new int[n];
        double[] key = new double[n];
        boolean[] in = new boolean[n];
        java.util.Arrays.fill(key, Double.MAX_VALUE);
        key[0] = 0; parent[0] = -1;
        List<List<Integer>> children = new ArrayList<>();
        for (int i = 0; i < n; i++) children.add(new ArrayList<>());
        for (int it = 0; it < n; it++) {                       // Prim's MST, O(n^2)
            int u = -1;
            for (int v = 0; v < n; v++) if (!in[v] && (u < 0 || key[v] < key[u])) u = v;
            in[u] = true;
            if (parent[u] >= 0) children.get(parent[u]).add(u);
            for (int v = 0; v < n; v++) if (!in[v] && d[u][v] < key[v]) { key[v] = d[u][v]; parent[v] = u; }
        }
        List<Integer> tour = tourOut == null ? new ArrayList<>() : tourOut;
        preorder(0, children, tour);                            // shortcut repeated vertices
        double cost = 0;
        for (int i = 0; i < n; i++) cost += d[tour.get(i)][tour.get((i + 1) % n)];
        return cost;
    }

    static void preorder(int u, List<List<Integer>> ch, List<Integer> out) {
        out.add(u);
        for (int c : ch.get(u)) preorder(c, ch, out);
    }

    static void randomPoints(int n, Random r) {
        double[][] pt = new double[n][2];
        for (double[] p : pt) { p[0] = r.nextDouble() * 100; p[1] = r.nextDouble() * 100; }
        d = new double[n][n];
        for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) d[i][j] = Math.hypot(pt[i][0] - pt[j][0], pt[i][1] - pt[j][1]);
    }

    public static void main(String[] args) {
        Random rnd = new Random(42);
        randomPoints(8, rnd);
        List<Integer> tour = new ArrayList<>();
        System.out.printf("8 random cities: optimal = %.2f, MST approx = %.2f, approx tour %s%n%n", exact(8), approx(8, tour), tour);

        System.out.printf("%4s %12s %12s %8s %14s %12s%n", "n", "optimal", "approx", "ratio", "exact (ms)", "approx (us)");
        for (int n = 5; n <= 12; n++) {
            randomPoints(n, rnd);
            long t0 = System.nanoTime(); double o = exact(n);
            long t1 = System.nanoTime(); double a = approx(n, null);
            long t2 = System.nanoTime();
            System.out.printf("%4d %12.2f %12.2f %8.3f %14.2f %12.2f%n", n, o, a, a / o, (t1 - t0) / 1e6, (t2 - t1) / 1e3);
        }
        System.out.println("Brute force time is multiplied by ~n per extra city; the approximation is <= 2 x optimal.");
    }
}
