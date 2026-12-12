/* Course: CSC478 Distributed Networking
 * Unit 6: Replication and consistency - quorum-based replication (Gifford's voting)
 * N replicas hold (version, value). A write first reads the version numbers from R replicas,
 * then stores (highest + 1, value) on W replicas; a read asks R replicas and returns the
 * value with the highest version. If R + W > N every read quorum overlaps the
 * last write quorum, so reads see the latest write; with R + W <= N stale reads appear.
 * Random quorums are tried many times and stale reads are counted.
 * Run: java dn_quorum_consistency.java
 */
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Random;

class dn_quorum_consistency {
    static int[] version;
    static int[] value;

    static void write(List<Integer> readQuorum, List<Integer> quorum, int newValue) {
        int maxVersion = 0;
        for (int r : readQuorum) maxVersion = Math.max(maxVersion, version[r]);   // learn current version
        for (int r : quorum) {
            version[r] = maxVersion + 1;
            value[r] = newValue;
        }
    }

    static int read(List<Integer> quorum) {
        int best = quorum.get(0);
        for (int r : quorum) if (version[r] > version[best]) best = r;
        return value[best];
    }

    static List<Integer> randomQuorum(int n, int size, Random rnd) {
        List<Integer> all = new ArrayList<>();
        for (int i = 0; i < n; i++) all.add(i);
        Collections.shuffle(all, rnd);
        return all.subList(0, size);
    }

    public static void main(String[] args) {
        int n = 5;
        int trials = 10_000;
        Random rnd = new Random(7);
        System.out.printf("N = %d replicas, %d write+read trials each%n", n, trials);
        System.out.printf("%3s %3s %8s %14s %s%n", "R", "W", "R+W>N", "stale reads", "note");
        int[][] configs = {{1, 5}, {5, 1}, {3, 3}, {2, 4}, {2, 3}, {1, 1}, {2, 2}};
        for (int[] c : configs) {
            int r = c[0], w = c[1];
            version = new int[n];
            value = new int[n];
            int stale = 0;
            for (int t = 1; t <= trials; t++) {
                write(randomQuorum(n, r, rnd), randomQuorum(n, w, rnd), t);
                if (read(randomQuorum(n, r, rnd)) != t) stale++;
            }
            String note = r == 1 && w == n ? "read-one/write-all (ROWA)"
                    : r == n && w == 1 ? "write-one/read-all"
                    : r + w > n ? "majority quorums overlap" : "quorums may miss each other";
            System.out.printf("%3d %3d %8b %14d %s%n", r, w, r + w > n, stale, note);
        }
        System.out.println("Also W > N/2 is needed so two concurrent writes cannot both succeed on disjoint sets.");
    }
}
