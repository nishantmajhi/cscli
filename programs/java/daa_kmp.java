/* Course: CSC325 Design and Analysis of Algorithms
 * String matching - Knuth-Morris-Pratt algorithm
 * The prefix function pi lets the matcher never move backwards in the text:
 * O(m) preprocessing + O(n) matching. Compared with the naive matcher on its worst case.
 * Run: java daa_kmp.java
 */
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

class daa_kmp {
    // pi[q] = length of the longest proper prefix of P[0..q] that is also a suffix of it
    static int[] prefixFunction(String P) {
        int m = P.length();
        int[] pi = new int[m];
        int k = 0;
        for (int q = 1; q < m; q++) {
            while (k > 0 && P.charAt(k) != P.charAt(q)) k = pi[k - 1];
            if (P.charAt(k) == P.charAt(q)) k++;
            pi[q] = k;
        }
        return pi;
    }

    static List<Integer> kmpMatch(String T, String P) {
        int[] pi = prefixFunction(P);
        List<Integer> shifts = new ArrayList<>();
        int q = 0;                                      // number of characters matched
        for (int i = 0; i < T.length(); i++) {
            while (q > 0 && P.charAt(q) != T.charAt(i)) q = pi[q - 1];  // fall back
            if (P.charAt(q) == T.charAt(i)) q++;
            if (q == P.length()) {                      // full match
                shifts.add(i - P.length() + 1);
                q = pi[q - 1];
            }
        }
        return shifts;
    }

    static int naiveCount(String T, String P) {
        int c = 0;
        for (int s = 0; s <= T.length() - P.length(); s++) {
            int j = 0;
            while (j < P.length() && T.charAt(s + j) == P.charAt(j)) j++;
            if (j == P.length()) c++;
        }
        return c;
    }

    public static void main(String[] args) {
        String P = "ababaca";
        System.out.println("Prefix function of " + P + ": " + Arrays.toString(prefixFunction(P)) + " (expected [0, 0, 1, 2, 3, 0, 1])");
        String T = "bacbababaabcbababacababacab";
        System.out.println("Matches of " + P + " in " + T + ": " + kmpMatch(T, P) + "\n");

        String pat = "a".repeat(999) + "b";
        System.out.println("Worst case for naive: text = a^n, pattern = a^999 b");
        System.out.printf("%10s %12s %12s%n", "n", "KMP (ms)", "naive (ms)");
        for (int n = 50000; n <= 800000; n *= 2) {
            String text = "a".repeat(n);
            long t0 = System.nanoTime(); kmpMatch(text, pat);
            long t1 = System.nanoTime(); naiveCount(text, pat);
            long t2 = System.nanoTime();
            System.out.printf("%10d %12.2f %12.2f%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6);
        }
    }
}
