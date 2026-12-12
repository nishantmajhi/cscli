/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 4: Greedy Algorithms - Kruskal's minimum spanning tree algorithm
 * Sort edges by weight; add an edge if it joins two different components (union-find
 * with union by rank + path compression). O(E log E). Timing on random graphs.
 * Run: java daa_kruskal_mst.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

class daa_kruskal_mst {
    record Edge(int u, int v, int w) {}

    static int[] parent, rank;

    static int find(int x) {
        if (parent[x] != x) parent[x] = find(parent[x]);   // path compression
        return parent[x];
    }

    static boolean union(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra == rb) return false;                         // would form a cycle
        if (rank[ra] < rank[rb]) { int t = ra; ra = rb; rb = t; }
        parent[rb] = ra;
        if (rank[ra] == rank[rb]) rank[ra]++;
        return true;
    }

    static List<Edge> kruskal(int n, List<Edge> edges) {
        parent = new int[n];
        rank = new int[n];
        for (int i = 0; i < n; i++) parent[i] = i;
        List<Edge> sorted = new ArrayList<>(edges);
        sorted.sort((a, b) -> Integer.compare(a.w(), b.w()));
        List<Edge> mst = new ArrayList<>();
        for (Edge e : sorted) {
            if (union(e.u(), e.v())) {
                mst.add(e);
                if (mst.size() == n - 1) break;
            }
        }
        return mst;
    }

    static List<Edge> randomConnectedGraph(int n, int m, Random r) {
        List<Edge> edges = new ArrayList<>();
        for (int v = 1; v < n; v++) edges.add(new Edge(r.nextInt(v), v, 1 + r.nextInt(1000))); // spanning tree
        for (int i = n - 1; i < m; i++) edges.add(new Edge(r.nextInt(n), r.nextInt(n), 1 + r.nextInt(1000)));
        return edges;
    }

    public static void main(String[] args) {
        List<Edge> g = List.of(new Edge(0, 1, 4), new Edge(0, 7, 8), new Edge(1, 2, 8), new Edge(1, 7, 11),
                new Edge(2, 3, 7), new Edge(2, 8, 2), new Edge(2, 5, 4), new Edge(3, 4, 9), new Edge(3, 5, 14),
                new Edge(4, 5, 10), new Edge(5, 6, 2), new Edge(6, 7, 1), new Edge(6, 8, 6), new Edge(7, 8, 7));
        int total = 0;
        System.out.println("MST edges (CLRS 9-vertex graph):");
        for (Edge e : kruskal(9, g)) {
            System.out.printf("  %d - %d  (w=%d)%n", e.u(), e.v(), e.w());
            total += e.w();
        }
        System.out.println("Total weight = " + total + " (expected 37)\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %10s %12s %14s%n", "V", "E", "time (ms)", "MST weight");
        for (int n = 1 << 12; n <= 1 << 18; n <<= 1) {
            List<Edge> edges = randomConnectedGraph(n, 8 * n, rnd);
            long t0 = System.nanoTime();
            List<Edge> mst = kruskal(n, edges);
            long t1 = System.nanoTime();
            long w = 0;
            for (Edge e : mst) w += e.w();
            System.out.printf("%10d %10d %12.2f %14d%n", n, edges.size(), (t1 - t0) / 1e6, w);
        }
    }
}
