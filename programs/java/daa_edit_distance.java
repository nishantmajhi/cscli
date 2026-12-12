/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Dynamic Programming - String editing (edit / Levenshtein distance)
 * D[i][j] = min(D[i-1][j] + 1, D[i][j-1] + 1, D[i-1][j-1] + (x_i != y_j)); O(mn).
 * Prints the edit operations for a sample and times the DP.
 * Run: java daa_edit_distance.java
 */
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Random;

class daa_edit_distance {
    static int[][] table(String x, String y) {
        int m = x.length(), n = y.length();
        int[][] D = new int[m + 1][n + 1];
        for (int i = 0; i <= m; i++) D[i][0] = i;   // delete all
        for (int j = 0; j <= n; j++) D[0][j] = j;   // insert all
        for (int i = 1; i <= m; i++)
            for (int j = 1; j <= n; j++) {
                int sub = D[i - 1][j - 1] + (x.charAt(i - 1) == y.charAt(j - 1) ? 0 : 1);
                D[i][j] = Math.min(sub, Math.min(D[i - 1][j] + 1, D[i][j - 1] + 1));
            }
        return D;
    }

    static List<String> operations(int[][] D, String x, String y) {
        List<String> ops = new ArrayList<>();
        int i = x.length(), j = y.length();
        while (i > 0 || j > 0) {
            if (i > 0 && j > 0 && D[i][j] == D[i - 1][j - 1] + (x.charAt(i - 1) == y.charAt(j - 1) ? 0 : 1)) {
                ops.add(x.charAt(i - 1) == y.charAt(j - 1) ? "keep " + x.charAt(i - 1)
                        : "replace " + x.charAt(i - 1) + " with " + y.charAt(j - 1));
                i--; j--;
            } else if (i > 0 && D[i][j] == D[i - 1][j] + 1) {
                ops.add("delete " + x.charAt(i - 1)); i--;
            } else {
                ops.add("insert " + y.charAt(j - 1)); j--;
            }
        }
        Collections.reverse(ops);
        return ops;
    }

    public static void main(String[] args) {
        String x = "kitten", y = "sitting";
        int[][] D = table(x, y);
        System.out.println("Edit distance(" + x + ", " + y + ") = " + D[x.length()][y.length()] + " (expected 3)");
        for (String op : operations(D, x, y)) System.out.println("  " + op);

        Random rnd = new Random(42);
        System.out.printf("%n%8s %10s %12s%n", "n", "distance", "time (ms)");
        for (int n = 500; n <= 8000; n *= 2) {
            StringBuilder a = new StringBuilder(), b = new StringBuilder();
            for (int i = 0; i < n; i++) { a.append((char) ('a' + rnd.nextInt(4))); b.append((char) ('a' + rnd.nextInt(4))); }
            long t0 = System.nanoTime();
            int d = table(a.toString(), b.toString())[n][n];
            long t1 = System.nanoTime();
            System.out.printf("%8d %10d %12.2f%n", n, d, (t1 - t0) / 1e6);
        }
    }
}
