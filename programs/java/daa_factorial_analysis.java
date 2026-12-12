/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 1: Foundation of Algorithm Analysis - detailed analysis of the factorial algorithm
 * Counts the basic operations of iterative and recursive factorial (RAM model) and
 * times them for increasing n, showing that both are O(n).
 * Run: java daa_factorial_analysis.java   (or: javac daa_factorial_analysis.java && java daa_factorial_analysis)
 */
import java.math.BigInteger;

class daa_factorial_analysis {
    static long ops; // number of multiplications (the basic operation)

    static BigInteger factIterative(int n) {
        BigInteger f = BigInteger.ONE;
        for (int i = 2; i <= n; i++) {
            f = f.multiply(BigInteger.valueOf(i));
            ops++;
        }
        return f;
    }

    // T(n) = T(n-1) + 1, T(0) = 0  =>  T(n) = n  (solved by substitution)
    static BigInteger factRecursive(int n) {
        if (n <= 1) return BigInteger.ONE;
        ops++;
        return BigInteger.valueOf(n).multiply(factRecursive(n - 1));
    }

    public static void main(String[] args) {
        System.out.println("10! iterative = " + factIterative(10));
        System.out.println("10! recursive = " + factRecursive(10));
        System.out.println();
        System.out.printf("%8s %14s %14s %14s %14s%n", "n", "iter ops", "iter (us)", "rec ops", "rec (us)");
        factIterative(2000); factRecursive(2000); // warm up the JIT
        for (int n = 250; n <= 4000; n *= 2) {
            ops = 0;
            long t0 = System.nanoTime();
            factIterative(n);
            long t1 = System.nanoTime();
            long iterOps = ops;
            ops = 0;
            long t2 = System.nanoTime();
            factRecursive(n);
            long t3 = System.nanoTime();
            System.out.printf("%8d %14d %14.1f %14d %14.1f%n", n, iterOps, (t1 - t0) / 1e3, ops, (t3 - t2) / 1e3);
        }
        System.out.println("Operation count grows linearly: T(n) = n - 1 multiplications => O(n).");
        System.out.println("Space: iterative O(1) variables, recursive O(n) stack frames.");
        System.out.println("(Times grow faster than n because BigInteger multiplication itself gets slower.)");
    }
}
