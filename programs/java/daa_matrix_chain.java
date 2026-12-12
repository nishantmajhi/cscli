/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Dynamic Programming - Matrix chain multiplication
 * m[i][j] = min over k of m[i][k] + m[k+1][j] + p(i-1) p(k) p(j); O(n^3) time, O(n^2) space.
 * Prints the optimal parenthesization and compares DP with plain recursion (exponential).
 * Run: java daa_matrix_chain.java
 */
import java.util.Random;

class daa_matrix_chain {
    static long[][] m;
    static int[][] s;

    static long matrixChainOrder(int[] p) {
        int n = p.length - 1;
        m = new long[n + 1][n + 1];
        s = new int[n + 1][n + 1];
        for (int len = 2; len <= n; len++)              // chain length
            for (int i = 1; i <= n - len + 1; i++) {
                int j = i + len - 1;
                m[i][j] = Long.MAX_VALUE;
                for (int k = i; k < j; k++) {
                    long q = m[i][k] + m[k + 1][j] + (long) p[i - 1] * p[k] * p[j];
                    if (q < m[i][j]) { m[i][j] = q; s[i][j] = k; }
                }
            }
        return m[1][n];
    }

    static String parens(int i, int j) {
        return i == j ? "A" + i : "(" + parens(i, s[i][j]) + parens(s[i][j] + 1, j) + ")";
    }

    static long recursive(int[] p, int i, int j) {   // no memo: exponential
        if (i == j) return 0;
        long best = Long.MAX_VALUE;
        for (int k = i; k < j; k++)
            best = Math.min(best, recursive(p, i, k) + recursive(p, k + 1, j) + (long) p[i - 1] * p[k] * p[j]);
        return best;
    }

    public static void main(String[] args) {
        int[] p = {30, 35, 15, 5, 10, 20, 25};   // CLRS example: A1 30x35 ... A6 20x25
        System.out.println("Minimum scalar multiplications = " + matrixChainOrder(p) + " (expected 15125)");
        System.out.println("Optimal order: " + parens(1, p.length - 1) + "\n");

        Random rnd = new Random(42);
        System.out.printf("%6s %14s %16s%n", "n", "DP (ms)", "recursion (ms)");
        for (int n = 4; n <= 18; n += 2) {
            int[] d = rnd.ints(n + 1, 5, 100).toArray();
            long t0 = System.nanoTime(); long a = matrixChainOrder(d);
            long t1 = System.nanoTime(); long b = recursive(d, 1, n);
            long t2 = System.nanoTime();
            if (a != b) throw new AssertionError();
            System.out.printf("%6d %14.3f %16.3f%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6);
        }
        System.out.printf("%n%6s %14s%n", "n", "DP (ms)");
        for (int n = 100; n <= 800; n *= 2) {
            int[] d = rnd.ints(n + 1, 5, 100).toArray();
            long t0 = System.nanoTime(); matrixChainOrder(d); long t1 = System.nanoTime();
            System.out.printf("%6d %14.2f%n", n, (t1 - t0) / 1e6);
        }
        System.out.println("DP grows ~8x per doubling (O(n^3)); plain recursion grows ~3x per +1 (exponential).");
    }
}
