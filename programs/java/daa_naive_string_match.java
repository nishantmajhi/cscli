/* Course: CSC325 Design and Analysis of Algorithms
 * String matching - naive (brute-force) string matcher
 * Tries every shift s = 0 .. n-m: O((n - m + 1) m) worst case (text aaaa..., pattern aa..ab).
 * Run: java daa_naive_string_match.java
 */
import java.util.ArrayList;
import java.util.List;

class daa_naive_string_match {
    static long comparisons;

    static List<Integer> naiveMatch(String text, String pat) {
        List<Integer> shifts = new ArrayList<>();
        int n = text.length(), m = pat.length();
        for (int s = 0; s <= n - m; s++) {
            int j = 0;
            while (j < m) {
                comparisons++;
                if (text.charAt(s + j) != pat.charAt(j)) break;
                j++;
            }
            if (j == m) shifts.add(s);
        }
        return shifts;
    }

    public static void main(String[] args) {
        String t = "abcabaabcabac", p = "abaa";
        System.out.println("Text \"" + t + "\", pattern \"" + p + "\" occurs at shifts " + naiveMatch(t, p) + " (expected [3])\n");

        int m = 100;
        String pat = "a".repeat(m - 1) + "b";
        System.out.println("Worst case: text = a^n, pattern = a^99 b");
        System.out.printf("%10s %16s %12s%n", "n", "comparisons", "time (ms)");
        for (int n = 10000; n <= 640000; n *= 2) {
            String text = "a".repeat(n);
            comparisons = 0;
            long t0 = System.nanoTime();
            naiveMatch(text, pat);
            long t1 = System.nanoTime();
            System.out.printf("%10d %16d %12.2f%n", n, comparisons, (t1 - t0) / 1e6);
        }
        System.out.println("comparisons = (n - m + 1) * m.");
    }
}
