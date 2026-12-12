/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 4: Greedy Algorithms - Prim's minimum spanning tree algorithm
 * Grow one tree from a start vertex, always adding the cheapest edge leaving it.
 * Array version O(V^2) vs binary-heap version O((V+E) log V), timed on random graphs.
 * Run: java daa_prim_mst.java
 */
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.PriorityQueue;
import java.util.Random;

class daa_prim_mst {
    // O(V^2) Prim on an adjacency matrix (0 = no edge). Returns MST weight.
    static long primMatrix(int[][] g, int[] parentOut) {
        int n = g.length;
        int[] key = new int[n];
        boolean[] inTree = new boolean[n];
        Arrays.fill(key, Integer.MAX_VALUE);
        Arrays.fill(parentOut, -1);
        key[0] = 0;
        long total = 0;
        for (int it = 0; it < n; it++) {
            int u = -1;
            for (int v = 0; v < n; v++) if (!inTree[v] && (u == -1 || key[v] < key[u])) u = v; // extract-min
            inTree[u] = true;
            total += key[u];
            for (int v = 0; v < n; v++)
                if (g[u][v] != 0 && !inTree[v] && g[u][v] < key[v]) { key[v] = g[u][v]; parentOut[v] = u; }
        }
        return total;
    }

    // O(E log V) Prim with a priority queue on adjacency lists (lazy deletion).
    static long primHeap(List<List<int[]>> adj) {
        int n = adj.size();
        boolean[] inTree = new boolean[n];
        PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> Integer.compare(a[1], b[1])); // {vertex, key}
        pq.add(new int[] {0, 0});
        long total = 0;
        while (!pq.isEmpty()) {
            int[] top = pq.poll();
            int u = top[0];
            if (inTree[u]) continue;
            inTree[u] = true;
            total += top[1];
            for (int[] e : adj.get(u)) if (!inTree[e[0]]) pq.add(new int[] {e[0], e[1]});
        }
        return total;
    }

    public static void main(String[] args) {
        int[][] g = {
            {0, 2, 0, 6, 0},
            {2, 0, 3, 8, 5},
            {0, 3, 0, 0, 7},
            {6, 8, 0, 0, 9},
            {0, 5, 7, 9, 0}};
        int[] parent = new int[g.length];
        long w = primMatrix(g, parent);
        System.out.println("MST edges:");
        for (int v = 1; v < g.length; v++) System.out.printf("  %d - %d  (w=%d)%n", parent[v], v, g[v][parent[v]]);
        System.out.println("Total weight = " + w + " (expected 16)\n");

        Random rnd = new Random(42);
        System.out.printf("%8s %10s %14s %14s %8s%n", "V", "E", "array (ms)", "heap (ms)", "equal");
        for (int n = 500; n <= 4000; n *= 2) {
            int[][] m = new int[n][n];
            List<List<int[]>> adj = new ArrayList<>();
            for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
            int edges = 0;
            for (int v = 1; v < n; v++) {
                int[] targets = {rnd.nextInt(v), rnd.nextInt(n), rnd.nextInt(n), rnd.nextInt(n)};
                for (int u : targets) {
                    if (u == v || m[u][v] != 0) continue;
                    int wt = 1 + rnd.nextInt(1000);
                    m[u][v] = m[v][u] = wt;
                    adj.get(u).add(new int[] {v, wt});
                    adj.get(v).add(new int[] {u, wt});
                    edges++;
                }
            }
            long t0 = System.nanoTime(); long a = primMatrix(m, new int[n]);
            long t1 = System.nanoTime(); long b = primHeap(adj);
            long t2 = System.nanoTime();
            System.out.printf("%8d %10d %14.2f %14.2f %8s%n", n, edges, (t1 - t0) / 1e6, (t2 - t1) / 1e6, a == b);
        }
    }
}
