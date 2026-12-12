/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 8: NP Completeness / Approximation - Vertex cover
 * Exact minimum vertex cover by brute force over all 2^n subsets (exponential) vs the
 * APPROX-VERTEX-COVER 2-approximation (pick an edge, take both ends) in O(V + E).
 * Run: java daa_vertex_cover_approx.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

class daa_vertex_cover_approx {
    static int[][] randomEdges(int n, int percent, Random r) {
        List<int[]> e = new ArrayList<>();
        for (int i = 0; i < n; i++) for (int j = i + 1; j < n; j++) if (r.nextInt(100) < percent) e.add(new int[] {i, j});
        return e.toArray(new int[0][]);
    }

    static boolean covers(long mask, int[][] edges) {
        for (int[] e : edges) if ((mask >> e[0] & 1) == 0 && (mask >> e[1] & 1) == 0) return false;
        return true;
    }

    static long exactCover(int n, int[][] edges) {      // try all subsets: O(2^n * E)
        long best = (1L << n) - 1;
        for (long mask = 0; mask < (1L << n); mask++)
            if (Long.bitCount(mask) < Long.bitCount(best) && covers(mask, edges)) best = mask;
        return best;
    }

    static long approxCover(int n, int[][] edges) {     // 2-approximation
        long cover = 0;
        for (int[] e : edges)
            if ((cover >> e[0] & 1) == 0 && (cover >> e[1] & 1) == 0)   // edge still uncovered
                cover |= 1L << e[0] | 1L << e[1];                         // take both endpoints
        return cover;
    }

    static String set(long mask) {
        StringBuilder sb = new StringBuilder("{");
        for (int i = 0; i < 64; i++) if ((mask >> i & 1) == 1) sb.append(sb.length() > 1 ? "," : "").append(i);
        return sb.append("}").toString();
    }

    public static void main(String[] args) {
        // CLRS figure 35.1 graph, vertices a..g -> 0..6
        int[][] g = {{0,1},{1,2},{2,3},{2,4},{3,4},{3,5},{3,6},{4,5}};
        System.out.println("Exact minimum cover : " + set(exactCover(7, g)));
        System.out.println("2-approximate cover : " + set(approxCover(7, g)) + "\n");

        Random rnd = new Random(42);
        System.out.printf("%4s %6s %10s %10s %8s %14s %12s%n", "n", "E", "optimal", "approx", "ratio", "exact (ms)", "approx (us)");
        for (int n = 8; n <= 24; n += 2) {
            int[][] e = randomEdges(n, 25, rnd);
            long t0 = System.nanoTime(); long ex = exactCover(n, e);
            long t1 = System.nanoTime(); long ap = approxCover(n, e);
            long t2 = System.nanoTime();
            int o = Long.bitCount(ex), a = Long.bitCount(ap);
            System.out.printf("%4d %6d %10d %10d %8.2f %14.2f %12.2f%n", n, e.length, o, a, (double) a / o, (t1 - t0) / 1e6, (t2 - t1) / 1e3);
        }
        System.out.println("Exact time doubles per extra vertex; the approximation stays within ratio 2.");
    }
}
