/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 1: Asymptotic Notations - Big-O, Big-Omega and Big-Theta, growth of functions
 * Tabulates log n, n, n log n, n^2, n^3, 2^n and n! and checks the definition of Big-O
 * numerically: f(n) = 3n^2 + 10n + 5 is O(n^2) with c = 4, n0 = 11, and Omega(n^2) with c = 3.
 * Also counts the basic operations executed by loops of different complexities.
 * Run: java daa_asymptotic_growth.java
 */
class daa_asymptotic_growth {
    static double log2(double x) { return Math.log(x) / Math.log(2); }

    static double factorial(int n) {
        double f = 1;
        for (int i = 2; i <= n; i++) {
            f *= i;
        }
        return f;
    }

    public static void main(String[] args) {
        System.out.println("Growth of common functions:");
        System.out.printf("%6s %8s %8s %10s %10s %12s %12s %12s%n", "n", "lg n", "n", "n lg n", "n^2", "n^3", "2^n", "n!");
        for (int n : new int[] {1, 2, 4, 8, 16, 32, 64}) {
            System.out.printf("%6d %8.1f %8d %10.0f %10d %12d %12.3g %12.3g%n", n, log2(n), n, n * log2(n),
                    (long) n * n, (long) n * n * n, Math.pow(2, n), factorial(n));
        }

        // Definition: f(n) = O(g(n)) if f(n) <= c g(n) for all n >= n0
        System.out.println("\nf(n) = 3n^2 + 10n + 5 versus g(n) = n^2:");
        System.out.printf("%6s %10s %10s %10s %12s %12s%n", "n", "f(n)", "3g(n)", "4g(n)", "f<=4g ?", "f>=3g ?");
        int n0 = -1;
        for (int n = 1; n <= 20; n++) {
            long f = 3L * n * n + 10L * n + 5;
            long g = (long) n * n;
            boolean upper = f <= 4 * g;
            if (upper && n0 < 0) {
                n0 = n;
            }
            if (n <= 3 || (n >= 9 && n <= 12) || n == 20) {
                System.out.printf("%6d %10d %10d %10d %12b %12b%n", n, f, 3 * g, 4 * g, upper, f >= 3 * g);
            }
        }
        System.out.println("So f(n) = O(n^2) with c = 4, n0 = " + n0 + "; f(n) = Omega(n^2) with c = 3, n0 = 1;");
        System.out.println("hence f(n) = Theta(n^2): 3 n^2 <= f(n) <= 4 n^2 for n >= " + n0 + ".");

        // Counting basic operations of loops
        System.out.println("\nBasic operations counted for loops of different complexity:");
        System.out.printf("%8s %12s %14s %16s %14s%n", "n", "log loop", "linear loop", "n log n loop", "nested loop");
        for (int n = 1000; n <= 16000; n *= 2) {
            long a = 0, b = 0, c = 0, d = 0;
            for (int i = 1; i < n; i *= 2) a++;                 // O(log n)
            for (int i = 0; i < n; i++) b++;                    // O(n)
            for (int i = 0; i < n; i++) for (int j = 1; j < n; j *= 2) c++;   // O(n log n)
            for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) d++;      // O(n^2)
            System.out.printf("%8d %12d %14d %16d %14d%n", n, a, b, c, d);
        }
        System.out.println("Doubling n: log loop +1, linear x2, n log n a bit over x2, nested x4.");
    }
}
