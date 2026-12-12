/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 2: Iterative Algorithms - GCD and Fibonacci numbers and their complexity
 * Compares Euclid's GCD with the naive (consecutive integer checking) GCD, and
 * exponential recursive Fibonacci with linear iterative Fibonacci, with timings.
 * Run: java daa_gcd_fibonacci.java
 */
class daa_gcd_fibonacci {
    static long steps;

    // Naive GCD: try every t from min(a,b) down to 1 -> O(min(a,b))
    static long gcdNaive(long a, long b) {
        for (long t = Math.min(a, b); t >= 1; t--) {
            steps++;
            if (a % t == 0 && b % t == 0) return t;
        }
        return Math.max(a, b);
    }

    // Euclid: gcd(a,b) = gcd(b, a mod b) -> O(log min(a,b))
    static long gcdEuclid(long a, long b) {
        while (b != 0) {
            steps++;
            long r = a % b;
            a = b;
            b = r;
        }
        return a;
    }

    // T(n) = T(n-1) + T(n-2) + 1 -> O(phi^n)
    static long fibRecursive(int n) {
        steps++;
        return n < 2 ? n : fibRecursive(n - 1) + fibRecursive(n - 2);
    }

    // O(n) time, O(1) space
    static long fibIterative(int n) {
        long a = 0, b = 1;
        for (int i = 0; i < n; i++) {
            steps++;
            long t = a + b;
            a = b;
            b = t;
        }
        return a;
    }

    public static void main(String[] args) {
        System.out.println("GCD: naive vs Euclid (inputs are consecutive Fibonacci numbers = worst case for Euclid)");
        System.out.printf("%14s %14s %10s %12s %10s %12s%n", "a", "b", "gcd", "naive steps", "euclid", "euclid steps");
        for (int k = 10; k <= 40; k += 6) {
            long a = fibIterative(k + 1), b = fibIterative(k);
            steps = 0; long g1 = gcdNaive(a, b); long s1 = steps;
            steps = 0; long g2 = gcdEuclid(a, b); long s2 = steps;
            System.out.printf("%14d %14d %10d %12d %10d %12d%n", a, b, g1, s1, g2, s2);
        }
        System.out.println("gcd(1071, 462) = " + gcdEuclid(1071, 462));

        System.out.println("\nFibonacci: recursive O(phi^n) vs iterative O(n)");
        System.out.printf("%6s %14s %14s %14s %12s%n", "n", "F(n)", "rec calls", "rec (ms)", "iter (us)");
        for (int n = 20; n <= 40; n += 4) {
            steps = 0;
            long t0 = System.nanoTime();
            long f = fibRecursive(n);
            long t1 = System.nanoTime();
            long calls = steps;
            long t2 = System.nanoTime();
            fibIterative(n);
            long t3 = System.nanoTime();
            System.out.printf("%6d %14d %14d %14.2f %12.2f%n", n, f, calls, (t1 - t0) / 1e6, (t3 - t2) / 1e3);
        }
        System.out.println("Each +4 in n multiplies recursive calls by about phi^4 = 6.85.");
    }
}
