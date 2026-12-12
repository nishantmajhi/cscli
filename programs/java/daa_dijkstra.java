/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 4: Greedy Algorithms - Dijkstra's single-source shortest path algorithm
 * Non-negative edge weights; priority-queue version O((V+E) log V). Prints distances
 * and paths for a sample graph and timing on random graphs of increasing size.
 * Run: java daa_dijkstra.java
 */
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedList;
import java.util.List;
import java.util.PriorityQueue;
import java.util.Random;

class daa_dijkstra {
    static long[] dijkstra(List<List<int[]>> adj, int src, int[] prev) {
        int n = adj.size();
        long[] dist = new long[n];
        Arrays.fill(dist, Long.MAX_VALUE);
        Arrays.fill(prev, -1);
        dist[src] = 0;
        PriorityQueue<long[]> pq = new PriorityQueue<>((a, b) -> Long.compare(a[1], b[1]));
        pq.add(new long[] {src, 0});
        while (!pq.isEmpty()) {
            long[] top = pq.poll();
            int u = (int) top[0];
            if (top[1] > dist[u]) continue;            // stale queue entry
            for (int[] e : adj.get(u)) {               // relax every edge (u, v)
                int v = e[0];
                long nd = dist[u] + e[1];
                if (nd < dist[v]) {
                    dist[v] = nd;
                    prev[v] = u;
                    pq.add(new long[] {v, nd});
                }
            }
        }
        return dist;
    }

    static void addEdge(List<List<int[]>> adj, int u, int v, int w) { adj.get(u).add(new int[] {v, w}); }

    public static void main(String[] args) {
        String[] name = {"s", "t", "x", "y", "z"};
        List<List<int[]>> g = new ArrayList<>();
        for (int i = 0; i < 5; i++) g.add(new ArrayList<>());
        // CLRS figure 24.6 (directed)
        addEdge(g, 0, 1, 10); addEdge(g, 0, 3, 5); addEdge(g, 1, 2, 1); addEdge(g, 1, 3, 2);
        addEdge(g, 2, 4, 4); addEdge(g, 3, 1, 3); addEdge(g, 3, 2, 9); addEdge(g, 3, 4, 2);
        addEdge(g, 4, 0, 7); addEdge(g, 4, 2, 6);
        int[] prev = new int[5];
        long[] d = dijkstra(g, 0, prev);
        for (int v = 0; v < 5; v++) {
            LinkedList<String> path = new LinkedList<>();
            for (int x = v; x != -1; x = prev[x]) path.addFirst(name[x]);
            System.out.printf("  dist(s, %s) = %2d   path %s%n", name[v], d[v], String.join(" -> ", path));
        }
        System.out.println("(expected s=0, t=8, x=9, y=5, z=7)\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %10s %12s%n", "V", "E", "time (ms)");
        for (int n = 1 << 12; n <= 1 << 18; n <<= 1) {
            List<List<int[]>> adj = new ArrayList<>();
            for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
            int m = 8 * n;
            for (int i = 0; i < m; i++) addEdge(adj, rnd.nextInt(n), rnd.nextInt(n), 1 + rnd.nextInt(1000));
            long t0 = System.nanoTime();
            dijkstra(adj, 0, new int[n]);
            long t1 = System.nanoTime();
            System.out.printf("%10d %10d %12.2f%n", n, m, (t1 - t0) / 1e6);
        }
    }
}
