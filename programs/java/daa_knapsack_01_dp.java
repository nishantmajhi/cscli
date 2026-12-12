/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 5: Dynamic Programming - Zero-One knapsack problem
 * Table V[i][w] = max(V[i-1][w], v_i + V[i-1][w - w_i]); O(nW) time (pseudo-polynomial).
 * Reconstructs the chosen items and times the DP for increasing n.
 * Run: java daa_knapsack_01_dp.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

class daa_knapsack_01_dp {
    static int[][] table(int[] wt, int[] val, int W) {
        int n = wt.length;
        int[][] V = new int[n + 1][W + 1];          // row 0 / column 0 are 0
        for (int i = 1; i <= n; i++)
            for (int w = 0; w <= W; w++) {
                V[i][w] = V[i - 1][w];               // skip item i
                if (wt[i - 1] <= w)                  // or take it
                    V[i][w] = Math.max(V[i][w], val[i - 1] + V[i - 1][w - wt[i - 1]]);
            }
        return V;
    }

    public static void main(String[] args) {
        int[] wt = {1, 3, 4, 5}, val = {1, 4, 5, 7};
        int W = 7;
        int[][] V = table(wt, val, W);
        System.out.println("DP table V[i][w]:");
        for (int i = 0; i <= wt.length; i++) {
            System.out.print("  i=" + i + ":");
            for (int w = 0; w <= W; w++) System.out.printf("%3d", V[i][w]);
            System.out.println();
        }
        List<Integer> chosen = new ArrayList<>();
        for (int i = wt.length, w = W; i > 0; i--)
            if (V[i][w] != V[i - 1][w]) { chosen.add(0, i); w -= wt[i - 1]; }
        System.out.println("Max value = " + V[wt.length][W] + ", items " + chosen + " (expected 9, items [2, 3])\n");

        Random rnd = new Random(42);
        System.out.printf("%8s %8s %14s %12s%n", "n", "W", "cells n*W", "time (ms)");
        for (int n = 100; n <= 1600; n *= 2) {
            int[] w2 = new int[n], v2 = new int[n];
            for (int i = 0; i < n; i++) { w2[i] = 1 + rnd.nextInt(100); v2[i] = 1 + rnd.nextInt(100); }
            int cap = 10 * n;
            long t0 = System.nanoTime();
            table(w2, v2, cap);
            long t1 = System.nanoTime();
            System.out.printf("%8d %8d %14d %12.2f%n", n, cap, (long) n * cap, (t1 - t0) / 1e6);
        }
        System.out.println("W grows with n here, so time grows ~4x per doubling (O(nW)).");
    }
}
