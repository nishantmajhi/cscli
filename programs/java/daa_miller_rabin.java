/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 7: Primality Testing - Miller-Rabin randomized primality test
 * Write n-1 = 2^t u; a witness a proves n composite. s random bases give error <= 2^-s
 * (actually 4^-s). Compared with trial division on increasingly large numbers.
 * Run: java daa_miller_rabin.java
 */
import java.math.BigInteger;
import java.util.Random;

class daa_miller_rabin {
    static final Random RNG = new Random(42);

    static long mulMod(long a, long b, long m) {      // a*b mod m without overflow
        return BigInteger.valueOf(a).multiply(BigInteger.valueOf(b)).mod(BigInteger.valueOf(m)).longValue();
    }

    static long powMod(long a, long e, long m) {
        long r = 1;
        a %= m;
        while (e > 0) {
            if ((e & 1) == 1) r = mulMod(r, a, m);
            a = mulMod(a, a, m);
            e >>= 1;
        }
        return r;
    }

    // true if a is a witness to the compositeness of n
    static boolean witness(long a, long n) {
        long u = n - 1;
        int t = 0;
        while (u % 2 == 0) { u /= 2; t++; }
        long x = powMod(a, u, n);
        for (int i = 0; i < t; i++) {
            long next = mulMod(x, x, n);
            if (next == 1 && x != 1 && x != n - 1) return true;   // nontrivial square root of 1
            x = next;
        }
        return x != 1;                                           // Fermat test fails
    }

    static boolean millerRabin(long n, int s) {
        if (n < 4) return n == 2 || n == 3;
        if (n % 2 == 0) return false;
        for (int j = 0; j < s; j++) {
            long a = 2 + Math.floorMod(RNG.nextLong(), n - 3);   // a in [2, n-2]
            if (witness(a, n)) return false;                      // definitely composite
        }
        return true;                                              // almost surely prime
    }

    static boolean trialDivision(long n) {
        if (n < 2) return false;
        for (long d = 2; d * d <= n; d++) if (n % d == 0) return false;
        return true;
    }

    public static void main(String[] args) {
        long[] tests = {2, 17, 561, 1105, 7919, 1_000_000_007L, 999_999_999_989L, 1_000_000_007L * 3};
        for (long n : tests)
            System.out.printf("%16d : Miller-Rabin says %-9s  trial division says %s%n", n,
                    millerRabin(n, 20) ? "prime" : "composite", trialDivision(n) ? "prime" : "composite");

        System.out.printf("%n%22s %16s %16s%n", "prime n", "trial div (ms)", "M-R s=20 (ms)");
        long[] primes = {1_000_003L, 100_000_007L, 10_000_000_019L, 1_000_000_000_039L, 100_000_000_000_031L, 1_000_000_000_000_000_003L};
        for (long p : primes) {
            long t0 = System.nanoTime(); boolean a = trialDivision(p);
            long t1 = System.nanoTime(); boolean b = millerRabin(p, 20);
            long t2 = System.nanoTime();
            System.out.printf("%22d %16.2f %16.2f   %s%n", p, (t1 - t0) / 1e6, (t2 - t1) / 1e6, a && b ? "both prime" : "MISMATCH");
        }
        System.out.println("Trial division is O(sqrt n) (exponential in digits); Miller-Rabin is O(s log^3 n).");
    }
}
