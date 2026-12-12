/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Dynamic Programming - Longest common subsequence
 * c[i][j] = c[i-1][j-1] + 1 if x_i = y_j, else max(c[i-1][j], c[i][j-1]); O(mn).
 * Prints the LCS of a sample and times the DP for increasing string length.
 * Run: java daa_lcs.java
 */
import java.util.Random;

class daa_lcs {
    static int[][] lcsTable(String x, String y) {
        int m = x.length(), n = y.length();
        int[][] c = new int[m + 1][n + 1];
        for (int i = 1; i <= m; i++)
            for (int j = 1; j <= n; j++)
                c[i][j] = x.charAt(i - 1) == y.charAt(j - 1) ? c[i - 1][j - 1] + 1
                        : Math.max(c[i - 1][j], c[i][j - 1]);
        return c;
    }

    static String reconstruct(int[][] c, String x, String y) {
        StringBuilder sb = new StringBuilder();
        int i = x.length(), j = y.length();
        while (i > 0 && j > 0) {
            if (x.charAt(i - 1) == y.charAt(j - 1)) { sb.append(x.charAt(i - 1)); i--; j--; }
            else if (c[i - 1][j] >= c[i][j - 1]) i--;
            else j--;
        }
        return sb.reverse().toString();
    }

    static String randomDna(int n, Random r) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) sb.append("ACGT".charAt(r.nextInt(4)));
        return sb.toString();
    }

    public static void main(String[] args) {
        String x = "ABCBDAB", y = "BDCABA";
        int[][] c = lcsTable(x, y);
        System.out.println("X = " + x + ", Y = " + y);
        System.out.println("LCS length = " + c[x.length()][y.length()] + ", one LCS = " + reconstruct(c, x, y) + " (expected length 4)\n");

        Random rnd = new Random(42);
        System.out.printf("%8s %12s %12s%n", "n", "LCS length", "time (ms)");
        for (int n = 500; n <= 8000; n *= 2) {
            String a = randomDna(n, rnd), b = randomDna(n, rnd);
            long t0 = System.nanoTime();
            int len = lcsTable(a, b)[n][n];
            long t1 = System.nanoTime();
            System.out.printf("%8d %12d %12.2f%n", n, len, (t1 - t0) / 1e6);
        }
        System.out.println("Time grows ~4x per doubling: Theta(mn).");
    }
}
