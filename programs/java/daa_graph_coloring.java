/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 6: Backtracking - Graph (m-)colouring
 * Assign one of m colours to each vertex so adjacent vertices differ; backtrack on conflict.
 * Finds the chromatic number of sample graphs and times the search on random graphs.
 * Run: java daa_graph_coloring.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_graph_coloring {
    static boolean[][] adj;
    static int[] color;
    static long nodes;

    static boolean safe(int v, int c) {
        for (int u = 0; u < adj.length; u++) if (adj[v][u] && color[u] == c) return false;
        return true;
    }

    static boolean colour(int v, int m) {
        nodes++;
        if (v == adj.length) return true;
        for (int c = 1; c <= m; c++) {
            if (safe(v, c)) {
                color[v] = c;
                if (colour(v + 1, m)) return true;
                color[v] = 0;                        // backtrack
            }
        }
        return false;
    }

    static int chromaticNumber(boolean[][] g) {
        adj = g;
        for (int m = 1; ; m++) {
            color = new int[g.length];
            if (colour(0, m)) return m;
        }
    }

    static boolean[][] fromEdges(int n, int[][] edges) {
        boolean[][] g = new boolean[n][n];
        for (int[] e : edges) g[e[0]][e[1]] = g[e[1]][e[0]] = true;
        return g;
    }

    public static void main(String[] args) {
        // Petersen graph: chromatic number 3
        int[][] petersen = {{0,1},{1,2},{2,3},{3,4},{4,0},{0,5},{1,6},{2,7},{3,8},{4,9},{5,7},{7,9},{9,6},{6,8},{8,5}};
        int k = chromaticNumber(fromEdges(10, petersen));
        System.out.println("Petersen graph: chromatic number = " + k + ", colouring " + Arrays.toString(color));
        boolean[][] k4 = fromEdges(4, new int[][] {{0,1},{0,2},{0,3},{1,2},{1,3},{2,3}});
        System.out.println("Complete graph K4: chromatic number = " + chromaticNumber(k4) + "\n");

        Random rnd = new Random(42);
        System.out.printf("%4s %10s %12s %12s%n", "n", "colours", "nodes", "time (ms)");
        for (int n = 10; n <= 35; n += 5) {
            boolean[][] g = new boolean[n][n];
            for (int i = 0; i < n; i++) for (int j = i + 1; j < n; j++) if (rnd.nextInt(100) < 30) g[i][j] = g[j][i] = true;
            nodes = 0;
            long t0 = System.nanoTime();
            int c = chromaticNumber(g);
            long t1 = System.nanoTime();
            System.out.printf("%4d %10d %12d %12.2f%n", n, c, nodes, (t1 - t0) / 1e6);
        }
    }
}
