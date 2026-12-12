/* Course: CSC478 Distributed Networking
 * Unit 6: Reliability, availability and reliability modelling
 * R(t) = e^(-lambda t) for a component with constant failure rate lambda = 1/MTTF;
 * series systems multiply reliabilities, parallel (redundant) systems multiply
 * unreliabilities; k-out-of-n and triple modular redundancy (TMR); availability
 * A = MTTF / (MTTF + MTTR). A Monte Carlo simulation checks the formulas.
 * Run: java dn_reliability_availability.java
 */
import java.util.Random;

class dn_reliability_availability {
    static double series(double... r) {
        double p = 1;
        for (double x : r) p *= x;
        return p;
    }

    static double parallel(double... r) {
        double q = 1;
        for (double x : r) q *= (1 - x);          // all must fail
        return 1 - q;
    }

    static double binom(int n, int k) {
        double c = 1;
        for (int i = 1; i <= k; i++) c = c * (n - k + i) / i;
        return c;
    }

    static double kOutOfN(int k, int n, double r) {   // at least k of n identical components work
        double sum = 0;
        for (int i = k; i <= n; i++) sum += binom(n, i) * Math.pow(r, i) * Math.pow(1 - r, n - i);
        return sum;
    }

    public static void main(String[] args) {
        double mttf = 1000;                        // hours
        double lambda = 1 / mttf;
        System.out.println("Single component, MTTF = 1000 h: R(t) = e^(-t/1000)");
        for (int t : new int[] {10, 100, 500, 1000, 2000}) {
            System.out.printf("  R(%4d h) = %.4f%n", t, Math.exp(-lambda * t));
        }

        double r = Math.exp(-lambda * 100);        // reliability of one component for a 100 h mission
        System.out.printf("%nFor a 100 h mission each component has R = %.4f%n", r);
        System.out.printf("  3 in series (all needed)      : %.4f%n", series(r, r, r));
        System.out.printf("  3 in parallel (any one enough): %.6f%n", parallel(r, r, r));
        System.out.printf("  2-out-of-3 (TMR with voter)   : %.6f%n", kOutOfN(2, 3, r));
        System.out.printf("  server pair in parallel, then in series with a network link R=0.99: %.6f%n",
                series(parallel(r, r), 0.99));

        // Monte Carlo check of the TMR figure
        Random rnd = new Random(1);
        int trials = 1_000_000, ok = 0;
        for (int i = 0; i < trials; i++) {
            int working = 0;
            for (int c = 0; c < 3; c++) {
                double lifetime = -Math.log(1 - rnd.nextDouble()) / lambda;     // exponential lifetime
                if (lifetime > 100) working++;
            }
            if (working >= 2) ok++;
        }
        System.out.printf("  TMR by simulation (%d trials) : %.6f%n", trials, (double) ok / trials);

        System.out.println("\nAvailability A = MTTF / (MTTF + MTTR):");
        double[][] cases = {{1000, 1}, {1000, 10}, {1000, 48}, {5000, 2}};
        for (double[] c : cases) {
            double a = c[0] / (c[0] + c[1]);
            double downtimeMinPerYear = (1 - a) * 365 * 24 * 60;
            System.out.printf("  MTTF %5.0f h, MTTR %3.0f h -> A = %.5f, downtime %.0f min/year, two replicas A = %.7f%n",
                    c[0], c[1], a, downtimeMinPerYear, parallel(a, a));
        }
    }
}
