/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 8: NP Completeness - CNF-SAT by brute force
 * Checking one assignment is polynomial (SAT is in NP), but trying all 2^n assignments
 * is exponential. Random 3-CNF formulas show the time doubling with each variable.
 * Run: java daa_sat_brute_force.java
 */
import java.util.Random;

class daa_sat_brute_force {
    // clause = array of literals: +k means x_k, -k means NOT x_k (k = 1..n)
    static boolean satisfies(int[][] cnf, long assignment) {   // the polynomial-time verifier
        for (int[] clause : cnf) {
            boolean sat = false;
            for (int lit : clause) {
                boolean val = (assignment >> (Math.abs(lit) - 1) & 1) == 1;
                if (lit > 0 ? val : !val) { sat = true; break; }
            }
            if (!sat) return false;
        }
        return true;
    }

    static long checked;

    static long bruteForce(int[][] cnf, int n) {   // returns satisfying assignment or -1
        checked = 0;
        for (long a = 0; a < (1L << n); a++) {
            checked++;
            if (satisfies(cnf, a)) return a;
        }
        return -1;
    }

    static String show(long a, int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= n; i++) sb.append("x").append(i).append('=').append((a >> (i - 1) & 1) == 1 ? "T " : "F ");
        return sb.toString();
    }

    public static void main(String[] args) {
        // (x1 v ~x2 v x3) ^ (~x1 v x2) ^ (~x3) ^ (x2 v x3)
        int[][] f = {{1, -2, 3}, {-1, 2}, {-3}, {2, 3}};
        long a = bruteForce(f, 3);
        System.out.println("Formula (x1 v ~x2 v x3)(~x1 v x2)(~x3)(x2 v x3)");
        System.out.println("Satisfying assignment: " + (a < 0 ? "none" : show(a, 3)));
        int[][] unsat = {{1}, {-1, 2}, {-2}};
        System.out.println("Formula (x1)(~x1 v x2)(~x2) is " + (bruteForce(unsat, 2) < 0 ? "UNSATISFIABLE" : "satisfiable") + "\n");

        Random rnd = new Random(42);
        System.out.println("Random 3-CNF with m = 4.3n clauses (hardest region), worst-case search:");
        System.out.printf("%4s %8s %14s %8s %12s%n", "n", "clauses", "assignments", "sat?", "time (ms)");
        for (int n = 10; n <= 24; n += 2) {
            int m = (int) (4.3 * n);
            int[][] cnf = new int[m][3];
            for (int[] c : cnf) for (int j = 0; j < 3; j++) c[j] = (1 + rnd.nextInt(n)) * (rnd.nextBoolean() ? 1 : -1);
            long t0 = System.nanoTime();
            long r = bruteForce(cnf, n);
            long t1 = System.nanoTime();
            System.out.printf("%4d %8d %14d %8s %12.2f%n", n, m, checked, r >= 0, (t1 - t0) / 1e6);
        }
        System.out.println("Unsatisfiable instances check all 2^n assignments: +2 variables = 4x time.");
    }
}
