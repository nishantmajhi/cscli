/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Memoization strategy - recursion vs memoization vs bottom-up DP
 * Same recurrence solved three ways: plain recursion (exponential), top-down memoized
 * recursion and bottom-up tabulation (both linear). Uses binomial coefficients C(n, k).
 * Run: java daa_memoization_fibonacci.java
 */
import java.util.HashMap;
import java.util.Map;

class daa_memoization_fibonacci {
    static long calls;

    static long fibPlain(int n) { calls++; return n < 2 ? n : fibPlain(n - 1) + fibPlain(n - 2); }

    static long fibMemo(int n, long[] memo) {          // top-down: solve on demand, remember
        calls++;
        if (n < 2) return n;
        if (memo[n] != 0) return memo[n];
        return memo[n] = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
    }

    static long fibTable(int n) {                      // bottom-up: fill table in order
        long[] f = new long[Math.max(2, n + 1)];
        f[1] = 1;
        for (int i = 2; i <= n; i++) f[i] = f[i - 1] + f[i - 2];
        return f[n];
    }

    // C(n,k) = C(n-1,k-1) + C(n-1,k)
    static long binomPlain(int n, int k) { calls++; return (k == 0 || k == n) ? 1 : binomPlain(n - 1, k - 1) + binomPlain(n - 1, k); }

    static long binomMemo(int n, int k, Map<Long, Long> memo) {
        calls++;
        if (k == 0 || k == n) return 1;
        long key = (long) n << 32 | k;
        Long v = memo.get(key);
        if (v != null) return v;
        long r = binomMemo(n - 1, k - 1, memo) + binomMemo(n - 1, k, memo);
        memo.put(key, r);
        return r;
    }

    public static void main(String[] args) {
        System.out.printf("%4s %14s %14s %12s %12s %12s%n", "n", "F(n)", "plain calls", "plain ms", "memo calls", "table F(n)");
        for (int n = 10; n <= 40; n += 5) {
            calls = 0;
            long t0 = System.nanoTime();
            long f = fibPlain(n);
            long t1 = System.nanoTime();
            long pc = calls;
            calls = 0;
            fibMemo(n, new long[n + 1]);
            System.out.printf("%4d %14d %14d %12.2f %12d %12d%n", n, f, pc, (t1 - t0) / 1e6, calls, fibTable(n));
        }
        System.out.println();
        System.out.printf("%8s %20s %14s %14s%n", "C(n,k)", "value", "plain calls", "memo calls");
        for (int n = 10; n <= 30; n += 5) {
            calls = 0; long v = binomPlain(n, n / 2); long pc = calls;
            calls = 0; binomMemo(n, n / 2, new HashMap<>());
            System.out.printf("%8s %20d %14d %14d%n", n + "," + n / 2, v, pc, calls);
        }
        System.out.println("Memoization keeps the recursive structure but solves each subproblem once.");
    }
}
