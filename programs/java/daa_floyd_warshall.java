/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Dynamic Programming - Floyd-Warshall all-pairs shortest paths
 * d_k[i][j] = min(d_{k-1}[i][j], d_{k-1}[i][k] + d_{k-1}[k][j]); Theta(V^3).
 * Prints the distance matrix for a sample digraph and times it for increasing V.
 * Run: java daa_floyd_warshall.java
 */
import java.util.Random;

class daa_floyd_warshall {
    static final int INF = Integer.MAX_VALUE / 2;   // half of max so INF + INF does not overflow

    static void floydWarshall(int[][] d, int[][] next) {
        int n = d.length;
        for (int k = 0; k < n; k++)                 // allow vertex k as an intermediate
            for (int i = 0; i < n; i++)
                for (int j = 0; j < n; j++)
                    if (d[i][k] + d[k][j] < d[i][j]) {
                        d[i][j] = d[i][k] + d[k][j];
                        if (next != null) next[i][j] = next[i][k];
                    }
    }

    public static void main(String[] args) {
        int[][] d = {
            {0, 3, 8, INF, -4},
            {INF, 0, INF, 1, 7},
            {INF, 4, 0, INF, INF},
            {2, INF, -5, 0, INF},
            {INF, INF, INF, 6, 0}};   // CLRS figure 25.1 (negative edges, no negative cycle)
        int n = d.length;
        int[][] next = new int[n][n];
        for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) next[i][j] = d[i][j] < INF ? j : -1;
        floydWarshall(d, next);
        System.out.println("All-pairs shortest distances (vertices 1..5):");
        for (int[] row : d) {
            for (int x : row) System.out.printf("%5s", x >= INF / 2 ? "INF" : String.valueOf(x));
            System.out.println();
        }
        StringBuilder path = new StringBuilder("1");
        for (int u = 0; u != 1; ) { u = next[u][1]; path.append(" -> ").append(u + 1); }
        System.out.println("Shortest path 1 to 2: " + path + " (length " + d[0][1] + ")\n");

        Random rnd = new Random(42);
        System.out.printf("%6s %12s%n", "V", "time (ms)");
        for (int v = 100; v <= 1600; v *= 2) {
            int[][] g = new int[v][v];
            for (int i = 0; i < v; i++)
                for (int j = 0; j < v; j++) g[i][j] = i == j ? 0 : (rnd.nextInt(10) < 3 ? 1 + rnd.nextInt(100) : INF);
            long t0 = System.nanoTime();
            floydWarshall(g, null);
            long t1 = System.nanoTime();
            System.out.printf("%6d %12.2f%n", v, (t1 - t0) / 1e6);
        }
        System.out.println("Time grows ~8x per doubling of V: Theta(V^3).");
    }
}
