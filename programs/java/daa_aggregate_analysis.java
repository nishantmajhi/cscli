/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 1: Foundation of Algorithm Analysis - concept of aggregate (amortized) analysis
 * A sequence of n operations costs T(n) in total, so each costs T(n)/n on average even if
 * one operation is expensive: binary counter increment (total < 2n bit flips), stack with
 * MULTIPOP (total <= 2n), and a doubling dynamic array (total copies < 2n).
 * Run: java daa_aggregate_analysis.java
 */
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Random;

class daa_aggregate_analysis {
    // Binary counter: INCREMENT flips trailing 1s to 0 and one 0 to 1
    static long counterFlips(int n, int bits) {
        int[] a = new int[bits];
        long flips = 0;
        for (int op = 0; op < n; op++) {
            int i = 0;
            while (i < bits && a[i] == 1) {
                a[i++] = 0;
                flips++;
            }
            if (i < bits) {
                a[i] = 1;
                flips++;
            }
        }
        return flips;
    }

    // Stack with PUSH, POP and MULTIPOP(k): each element is popped at most once after its push
    static long stackCost(int n, long seed) {
        Random rnd = new Random(seed);
        Deque<Integer> stack = new ArrayDeque<>();
        long cost = 0;
        for (int op = 0; op < n; op++) {
            long c;
            if (rnd.nextInt(10) < 7) {                   // 70% pushes
                stack.push(op);
                c = 1;
            } else {                                     // multipop a random k
                int k = rnd.nextInt(50) + 1;
                c = 0;
                while (!stack.isEmpty() && k-- > 0) {
                    stack.pop();
                    c++;
                }
            }
            cost += c;                                   // one MULTIPOP may cost up to 50
        }
        return cost;
    }

    // Dynamic array: double the capacity when full; count element copies
    static long arrayCopies(int n) {
        int capacity = 1;
        int size = 0;
        long copies = 0;
        for (int op = 0; op < n; op++) {
            if (size == capacity) {
                copies += size;                          // copy everything into a twice-as-big array
                capacity *= 2;
            }
            size++;                                      // the insertion itself
        }
        return copies;
    }

    public static void main(String[] args) {
        System.out.printf("%10s %16s %10s %16s %10s %16s %10s%n", "n", "counter flips", "per op",
                "stack cost", "per op", "array copies", "per op");
        for (int n = 1000; n <= 1_000_000; n *= 10) {
            long f = counterFlips(n, 32);
            long s = stackCost(n, 42);
            long c = arrayCopies(n);
            System.out.printf("%10d %16d %10.3f %16d %10.3f %16d %10.3f%n", n, f, (double) f / n,
                    s, (double) s / n, c, (double) c / n);
        }
        System.out.println("Aggregate bounds: counter < 2n, stack <= 2n, array copies < 2n,");
        System.out.println("so each operation costs O(1) amortized although single operations can cost O(n).");
    }
}
