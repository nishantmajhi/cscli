/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 4: Greedy Algorithms - Fractional knapsack
 * Take items in decreasing value/weight ratio, splitting the last one: optimal, O(n log n).
 * Prints the chosen items for a sample and a timing table for increasing n.
 * Run: java daa_fractional_knapsack.java
 */
import java.util.Arrays;
import java.util.Comparator;
import java.util.Random;

class daa_fractional_knapsack {
    record Item(String name, double weight, double value) {
        double ratio() { return value / weight; }
    }

    static double fractionalKnapsack(Item[] items, double capacity, boolean verbose) {
        Item[] sorted = items.clone();
        Arrays.sort(sorted, Comparator.comparingDouble(Item::ratio).reversed()); // greedy choice
        double total = 0, remaining = capacity;
        for (Item it : sorted) {
            if (remaining <= 0) break;
            double take = Math.min(it.weight(), remaining);
            total += take / it.weight() * it.value();
            remaining -= take;
            if (verbose)
                System.out.printf("  take %5.1f of %-3s (w=%4.0f, v=%4.0f, v/w=%.2f)%n", take, it.name(), it.weight(), it.value(), it.ratio());
        }
        return total;
    }

    public static void main(String[] args) {
        Item[] items = {new Item("A", 10, 60), new Item("B", 20, 100), new Item("C", 30, 120)};
        System.out.println("Capacity 50:");
        double best = fractionalKnapsack(items, 50, true);
        System.out.println("Maximum value = " + best + "  (expected 240.0)\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %14s %16s%n", "n", "time (ms)", "value");
        for (int n = 1 << 14; n <= 1 << 21; n <<= 1) {
            Item[] in = new Item[n];
            for (int i = 0; i < n; i++) in[i] = new Item("x", 1 + rnd.nextInt(100), 1 + rnd.nextInt(100));
            long t0 = System.nanoTime();
            double v = fractionalKnapsack(in, n * 10.0, false);
            long t1 = System.nanoTime();
            System.out.printf("%10d %14.2f %16.1f%n", n, (t1 - t0) / 1e6, v);
        }
    }
}
