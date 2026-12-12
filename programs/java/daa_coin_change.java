/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Dynamic Programming - Coin change (greedy vs dynamic programming)
 * DP finds the minimum number of coins for any denominations in O(nA); greedy can fail
 * (coins {1,3,4}, amount 6: greedy 4+1+1, optimal 3+3). Also counts the number of ways.
 * Run: java daa_coin_change.java
 */
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

class daa_coin_change {
    static List<Integer> minCoinsDP(int[] coins, int amount) {
        int[] best = new int[amount + 1], last = new int[amount + 1];
        Arrays.fill(best, Integer.MAX_VALUE);
        best[0] = 0;
        for (int a = 1; a <= amount; a++)
            for (int c : coins)
                if (c <= a && best[a - c] != Integer.MAX_VALUE && best[a - c] + 1 < best[a]) {
                    best[a] = best[a - c] + 1;
                    last[a] = c;
                }
        List<Integer> used = new ArrayList<>();
        if (best[amount] == Integer.MAX_VALUE) return null;
        for (int a = amount; a > 0; a -= last[a]) used.add(last[a]);
        return used;
    }

    static List<Integer> greedy(int[] coins, int amount) {
        int[] c = coins.clone();
        Arrays.sort(c);
        List<Integer> used = new ArrayList<>();
        for (int i = c.length - 1; i >= 0; i--)
            while (amount >= c[i]) { amount -= c[i]; used.add(c[i]); }
        return amount == 0 ? used : null;
    }

    static long countWays(int[] coins, int amount) {
        long[] ways = new long[amount + 1];
        ways[0] = 1;
        for (int c : coins)                       // coin loop outside -> combinations, not permutations
            for (int a = c; a <= amount; a++) ways[a] += ways[a - c];
        return ways[amount];
    }

    public static void main(String[] args) {
        int[] coins = {1, 3, 4};
        System.out.println("Coins {1,3,4}, amount 6");
        System.out.println("  greedy : " + greedy(coins, 6));
        System.out.println("  DP     : " + minCoinsDP(coins, 6));
        int[] npr = {1, 2, 5, 10, 20, 50, 100};
        System.out.println("Nepali-rupee-like coins, amount 289: DP " + minCoinsDP(npr, 289) + ", greedy " + greedy(npr, 289));
        System.out.println("Ways to make 100 with {1,2,5,10,20,50,100}: " + countWays(npr, 100) + "\n");

        System.out.printf("%10s %10s %12s%n", "amount", "coins", "time (ms)");
        int[] many = {1, 7, 13, 29, 31, 47, 53, 97};
        for (int a = 10000; a <= 1280000; a *= 2) {
            long t0 = System.nanoTime();
            int k = minCoinsDP(many, a).size();
            long t1 = System.nanoTime();
            System.out.printf("%10d %10d %12.2f%n", a, k, (t1 - t0) / 1e6);
        }
    }
}
