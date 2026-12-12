/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 4: Greedy Algorithms - Job sequencing with deadlines
 * Sort jobs by profit (descending) and place each in the latest free slot before its
 * deadline. Simple slot search is O(n^2); a disjoint-set version is near O(n log n).
 * Run: java daa_job_sequencing.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_job_sequencing {
    record Job(String id, int deadline, int profit) {}

    // Classic O(n^2) version: scan backwards for a free slot.
    static int sequenceSimple(Job[] jobs, String[] schedule) {
        Job[] js = jobs.clone();
        Arrays.sort(js, (a, b) -> b.profit() - a.profit());
        int maxD = 0;
        for (Job j : js) maxD = Math.max(maxD, j.deadline());
        boolean[] used = new boolean[maxD + 1];
        int profit = 0;
        for (Job j : js) {
            for (int t = j.deadline(); t >= 1; t--) {
                if (!used[t]) {
                    used[t] = true;
                    profit += j.profit();
                    if (schedule != null) schedule[t] = j.id();
                    break;
                }
            }
        }
        return profit;
    }

    // Faster version: parent[t] = latest free slot <= t (union-find with path compression).
    static int find(int[] parent, int t) {
        while (parent[t] != t) { parent[t] = parent[parent[t]]; t = parent[t]; }
        return t;
    }

    static int sequenceDSU(Job[] jobs) {
        Job[] js = jobs.clone();
        Arrays.sort(js, (a, b) -> b.profit() - a.profit());
        int maxD = 0;
        for (Job j : js) maxD = Math.max(maxD, j.deadline());
        int[] parent = new int[maxD + 1];
        for (int i = 0; i <= maxD; i++) parent[i] = i;
        int profit = 0;
        for (Job j : js) {
            int slot = find(parent, Math.min(j.deadline(), maxD));
            if (slot > 0) { profit += j.profit(); parent[slot] = slot - 1; }
        }
        return profit;
    }

    public static void main(String[] args) {
        Job[] jobs = {new Job("J1", 2, 100), new Job("J2", 1, 19), new Job("J3", 2, 27),
                      new Job("J4", 1, 25), new Job("J5", 3, 15)};
        String[] schedule = new String[4];
        int p = sequenceSimple(jobs, schedule);
        System.out.println("Schedule (slot 1..3): " + Arrays.toString(Arrays.copyOfRange(schedule, 1, 4)));
        System.out.println("Total profit = " + p + "  (expected 142: J3, J1, J5)\n");

        Random rnd = new Random(42);
        System.out.printf("%8s %14s %14s %8s%n", "n", "simple (ms)", "DSU (ms)", "equal");
        for (int n = 1000; n <= 32000; n *= 2) {
            Job[] in = new Job[n];
            for (int i = 0; i < n; i++) in[i] = new Job("j" + i, 1 + rnd.nextInt(n), 1 + rnd.nextInt(1000));
            long t0 = System.nanoTime(); int a = sequenceSimple(in, null);
            long t1 = System.nanoTime(); int b = sequenceDSU(in);
            long t2 = System.nanoTime();
            System.out.printf("%8d %14.2f %14.2f %8s%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6, a == b);
        }
    }
}
