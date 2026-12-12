/* Course: CSC325 Design and Analysis of Algorithms
 * String matching - Rabin-Karp algorithm
 * Compares rolling hashes (mod a prime q) and verifies only on a hash hit:
 * expected O(n + m), worst case O((n - m + 1) m). Counts spurious hits.
 * Run: java daa_rabin_karp.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

class daa_rabin_karp {
    static long spurious;

    static List<Integer> rabinKarp(String T, String P, int d, int q) {
        List<Integer> shifts = new ArrayList<>();
        int n = T.length(), m = P.length();
        if (m > n) return shifts;
        long h = 1;
        for (int i = 0; i < m - 1; i++) h = h * d % q;          // h = d^(m-1) mod q
        long p = 0, t = 0;
        for (int i = 0; i < m; i++) {                            // preprocessing
            p = (d * p + P.charAt(i)) % q;
            t = (d * t + T.charAt(i)) % q;
        }
        for (int s = 0; s <= n - m; s++) {
            if (p == t) {
                if (T.regionMatches(s, P, 0, m)) shifts.add(s);
                else spurious++;                                 // hash collision
            }
            if (s < n - m)                                       // roll: drop T[s], add T[s+m]
                t = Math.floorMod(d * (t - T.charAt(s) * h) + T.charAt(s + m), q);
        }
        return shifts;
    }

    public static void main(String[] args) {
        // CLRS example with digits, d = 10, q = 13
        String T = "2359023141526739921", P = "31415";
        spurious = 0;
        System.out.println("Text " + T + ", pattern " + P + " (d=10, q=13)");
        System.out.println("Match at shifts " + rabinKarp(T, P, 10, 13) + ", spurious hits = " + spurious + "\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %10s %12s %12s%n", "n", "matches", "spurious", "time (ms)");
        for (int n = 1 << 16; n <= 1 << 22; n <<= 1) {
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < n; i++) sb.append((char) ('a' + rnd.nextInt(4)));
            String text = sb.toString(), pat = text.substring(n / 2, n / 2 + 12);
            spurious = 0;
            long t0 = System.nanoTime();
            int k = rabinKarp(text, pat, 256, 1_000_000_007).size();
            long t1 = System.nanoTime();
            System.out.printf("%10d %10d %12d %12.2f%n", n, k, spurious, (t1 - t0) / 1e6);
        }
        System.out.println("With a large prime q spurious hits are rare and time is linear.");
    }
}
