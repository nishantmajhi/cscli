/* Course: CSC478 Distributed Networking
 * Unit 8: P2P computing - a structured peer-to-peer overlay (Chord distributed hash table)
 * Peers and keys are hashed onto a ring of 2^m identifiers; a key is stored at its
 * successor peer. Each peer keeps a finger table (successor of n + 2^i), so a lookup
 * takes O(log N) hops instead of walking the ring. Shows joins and key movement too.
 * Run: java dn_chord_p2p_lookup.java
 */
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.*;

class dn_chord_p2p_lookup {
    static final int M = 8;                          // identifier bits: ring of 256 ids
    static final int RING = 1 << M;
    static final TreeSet<Integer> peers = new TreeSet<>();

    static int hash(String s) {
        try {
            byte[] d = MessageDigest.getInstance("SHA-1").digest(s.getBytes(StandardCharsets.UTF_8));
            return ((d[0] & 0xff) << 8 | (d[1] & 0xff)) % RING;
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    static int successor(int id) {
        Integer s = peers.ceiling(((id % RING) + RING) % RING);
        return s != null ? s : peers.first();        // wrap around the ring
    }

    // true if x lies in the ring interval (a, b]
    static boolean inInterval(int x, int a, int b) {
        if (a < b) return x > a && x <= b;
        return x > a || x <= b;
    }

    static int[] fingers(int n) {
        int[] f = new int[M];
        for (int i = 0; i < M; i++) f[i] = successor(n + (1 << i));
        return f;
    }

    // Iterative lookup from peer 'start' using finger tables; returns the path of peers
    static List<Integer> lookup(int start, int key) {
        List<Integer> path = new ArrayList<>();
        int n = start;
        path.add(n);
        while (!inInterval(key, n, successor(n + 1))) {
            int[] f = fingers(n);
            int next = n;
            for (int i = M - 1; i >= 0; i--) {                    // closest preceding finger
                if (inInterval(f[i], n, key) && f[i] != key) { next = f[i]; break; }
            }
            if (next == n) next = successor(n + 1);
            n = next;
            path.add(n);
        }
        path.add(successor(n + 1));                               // the node responsible for the key
        return path;
    }

    public static void main(String[] args) {
        for (int i = 1; i <= 12; i++) peers.add(hash("peer-" + i));
        System.out.println("Ring of " + RING + " ids, " + peers.size() + " peers: " + peers);
        int p0 = peers.first();
        System.out.println("Finger table of peer " + p0 + " (successor of n + 2^i):");
        int[] f = fingers(p0);
        for (int i = 0; i < M; i++) System.out.printf("  i=%d start=%3d -> %3d%n", i, (p0 + (1 << i)) % RING, f[i]);

        String[] files = {"song.mp3", "notes.pdf", "movie.mkv", "syllabus.txt", "photo.jpg"};
        System.out.println("Lookups from peer " + p0 + ":");
        for (String file : files) {
            int k = hash(file);
            List<Integer> path = lookup(p0, k);
            int owner = path.get(path.size() - 1);
            System.out.printf("  %-13s key %3d -> stored at peer %3d, path %s (%d hops)%n",
                    file, k, owner, path, path.size() - 1);
            if (owner != successor(k)) throw new AssertionError("wrong owner");
        }

        // A new peer joins: only the keys between its predecessor and itself move to it
        int newPeer = hash("peer-new");
        Map<String, Integer> before = new LinkedHashMap<>();
        for (String file : files) before.put(file, successor(hash(file)));
        peers.add(newPeer);
        System.out.println("Peer " + newPeer + " joins; keys that move:");
        boolean moved = false;
        for (String file : files) {
            int now = successor(hash(file));
            if (now != before.get(file)) {
                System.out.println("  " + file + " moves from " + before.get(file) + " to " + now);
                moved = true;
            }
        }
        if (!moved) System.out.println("  none of the sample keys (only keys in (predecessor, " + newPeer + "] move)");
        System.out.printf("Average path length over all keys: %.2f hops (log2 N = %.2f)%n", averageHops(), Math.log(peers.size()) / Math.log(2));
    }

    static double averageHops() {
        long total = 0, count = 0;
        for (int start : peers) {
            for (int k = 0; k < RING; k++) {
                total += lookup(start, k).size() - 1;
                count++;
            }
        }
        return (double) total / count;
    }
}
