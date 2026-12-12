/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 1: Recurrences - recursion tree, substitution and Master theorem
 * Evaluates recurrences T(n) = aT(n/b) + f(n) numerically and compares them with the
 * bound predicted by the Master theorem (the ratio settles to a constant).
 * Run: java daa_recurrence_master_theorem.java
 */
import java.util.HashMap;
import java.util.Map;
import java.util.function.DoubleUnaryOperator;

class daa_recurrence_master_theorem {
    // Evaluate T(n) = a*T(n/b) + f(n), T(1) = 1, with memoization.
    static double solve(long n, int a, int b, DoubleUnaryOperator f, Map<Long, Double> memo) {
        if (n <= 1) return 1;
        Double cached = memo.get(n);
        if (cached != null) return cached;
        double t = a * solve(n / b, a, b, f, memo) + f.applyAsDouble(n);
        memo.put(n, t);
        return t;
    }

    static void show(String title, int a, int b, DoubleUnaryOperator f, String boundName, DoubleUnaryOperator bound) {
        System.out.println(title + "   Master theorem => " + boundName);
        System.out.printf("%12s %18s %18s %10s%n", "n", "T(n)", "bound", "ratio");
        for (long n = 1L << 4; n <= 1L << 24; n <<= 4) {
            double t = solve(n, a, b, f, new HashMap<>());
            double g = bound.applyAsDouble(n);
            System.out.printf("%12d %18.0f %18.0f %10.3f%n", n, t, g, t / g);
        }
        System.out.println();
    }

    static double lg(double x) { return Math.log(x) / Math.log(2); }

    public static void main(String[] args) {
        // Case 1: f(n) = O(n^(log_b a - e))  -> Theta(n^log_b a)
        show("T(n) = 8T(n/2) + n^2 (case 1)", 8, 2, n -> n * n, "Theta(n^3)", n -> n * n * n);
        // Case 2: f(n) = Theta(n^log_b a)    -> Theta(n^log_b a * lg n)   (merge sort)
        show("T(n) = 2T(n/2) + n   (case 2)", 2, 2, n -> n, "Theta(n lg n)", n -> n * lg(n));
        // Case 3: f(n) = Omega(n^(log_b a + e)) and regularity -> Theta(f(n))
        show("T(n) = 2T(n/2) + n^2 (case 3)", 2, 2, n -> n * n, "Theta(n^2)", n -> n * n);
        // Binary search: a=1, b=2, f=1 -> case 2 -> Theta(lg n)
        show("T(n) = T(n/2) + 1    (case 2)", 1, 2, n -> 1, "Theta(lg n)", n -> lg(n));
    }
}
