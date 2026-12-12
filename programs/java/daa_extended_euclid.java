/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 7: Number Theoretic Algorithms - Euclid's and extended Euclid's algorithms,
 * solving modular linear equations ax = b (mod n) and modular inverse.
 * Extended Euclid returns (d, x, y) with d = gcd(a, b) = ax + by; O(log b) steps.
 * Run: java daa_extended_euclid.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

class daa_extended_euclid {
    static long steps;

    static long gcd(long a, long b) { steps++; return b == 0 ? a : gcd(b, a % b); }

    // returns {d, x, y} such that d = gcd(a, b) = a*x + b*y
    static long[] extendedEuclid(long a, long b) {
        if (b == 0) return new long[] {a, 1, 0};
        long[] r = extendedEuclid(b, a % b);
        return new long[] {r[0], r[2], r[1] - (a / b) * r[2]};
    }

    // all solutions of a x = b (mod n); empty if gcd(a, n) does not divide b
    static List<Long> modularLinearSolver(long a, long b, long n) {
        long[] r = extendedEuclid(a, n);
        long d = r[0], x = r[1];
        List<Long> sols = new ArrayList<>();
        if (b % d != 0) return sols;
        long x0 = Math.floorMod(x * (b / d), n);
        for (long i = 0; i < d; i++) sols.add((x0 + i * (n / d)) % n);
        return sols;
    }

    public static void main(String[] args) {
        long[] r = extendedEuclid(99, 78);
        System.out.printf("gcd(99, 78) = %d = 99*(%d) + 78*(%d)%n", r[0], r[1], r[2]);
        System.out.println("Solutions of 14x = 30 (mod 100): " + modularLinearSolver(14, 30, 100) + " (expected [95, 45])");
        System.out.println("Solutions of 6x = 5 (mod 9): " + modularLinearSolver(6, 5, 9) + " (none: gcd 3 does not divide 5)");
        long inv = Math.floorMod(extendedEuclid(3, 11)[1], 11);
        System.out.println("Inverse of 3 mod 11 = " + inv + " (3*" + inv + " mod 11 = " + (3 * inv % 11) + ")\n");

        // Lame's theorem: consecutive Fibonacci numbers are the worst case.
        Random rnd = new Random(42);
        System.out.printf("%22s %12s %18s%n", "a (~ size)", "Fib steps", "random avg steps");
        long f0 = 1, f1 = 1;
        for (int k = 2; k <= 90; k++) {
            long t = f0 + f1; f0 = f1; f1 = t;
            if (k % 10 == 0) {
                steps = 0; gcd(f1, f0); long fs = steps;
                long total = 0;
                for (int i = 0; i < 1000; i++) {
                    steps = 0;
                    gcd(Math.floorMod(rnd.nextLong(), f1) + 1, Math.floorMod(rnd.nextLong(), f0) + 1);
                    total += steps;
                }
                System.out.printf("%22d %12d %18.1f%n", f1, fs, total / 1000.0);
            }
        }
        System.out.println("Steps grow linearly in the number of digits: O(log n).");
    }
}
