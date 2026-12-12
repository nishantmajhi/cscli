/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 6: Backtracking - Hamiltonian cycle
 * Extend a path one vertex at a time, backtracking when no unvisited neighbour remains;
 * a cycle exists if the last vertex is adjacent to the start. Worst case O(n!).
 * Run: java daa_hamiltonian_cycle.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_hamiltonian_cycle {
    static boolean[][] g;
    static int[] path;
    static boolean[] visited;
    static long nodes;

    static boolean extend(int pos) {
        nodes++;
        int n = g.length;
        if (pos == n) return g[path[n - 1]][path[0]];       // close the cycle
        for (int v = 1; v < n; v++) {
            if (!visited[v] && g[path[pos - 1]][v]) {
                visited[v] = true; path[pos] = v;
                if (extend(pos + 1)) return true;
                visited[v] = false;                          // backtrack
            }
        }
        return false;
    }

    static int[] hamiltonian(boolean[][] graph) {
        g = graph;
        int n = g.length;
        path = new int[n];
        visited = new boolean[n];
        visited[0] = true;                                   // start at vertex 0
        return extend(1) ? path : null;
    }

    static boolean[][] build(int n, int[][] edges) {
        boolean[][] m = new boolean[n][n];
        for (int[] e : edges) m[e[0]][e[1]] = m[e[1]][e[0]] = true;
        return m;
    }

    public static void main(String[] args) {
        boolean[][] g1 = build(5, new int[][] {{0,1},{0,3},{1,2},{1,3},{1,4},{2,4},{3,4}});
        int[] c = hamiltonian(g1);
        System.out.println("Graph 1 cycle: " + (c == null ? "none" : Arrays.toString(c) + " -> 0"));
        boolean[][] g2 = build(5, new int[][] {{0,1},{0,3},{1,2},{1,3},{1,4},{2,4}});
        c = hamiltonian(g2);
        System.out.println("Graph 2 cycle: " + (c == null ? "none (vertex 3 cannot be passed through)" : Arrays.toString(c)) + "\n");

        Random rnd = new Random(42);
        System.out.printf("%4s %8s %14s %12s%n", "n", "found", "nodes", "time (ms)");
        for (int n = 8; n <= 24; n += 2) {
            boolean[][] m = new boolean[n][n];
            for (int i = 0; i < n; i++) for (int j = i + 1; j < n; j++) if (rnd.nextInt(100) < 35) m[i][j] = m[j][i] = true;
            nodes = 0;
            long t0 = System.nanoTime();
            boolean found = hamiltonian(m) != null;
            long t1 = System.nanoTime();
            System.out.printf("%4d %8s %14d %12.2f%n", n, found, nodes, (t1 - t0) / 1e6);
        }
    }
}
