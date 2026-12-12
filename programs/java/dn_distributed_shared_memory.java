/* Course: CSC478 Distributed Networking
 * Unit 3: Distributed Shared Memory - design, implementation and consistency models
 * (1) A page-based DSM with a write-invalidate protocol: nodes cache pages read-only;
 *     a write invalidates every other copy, so all nodes see one value (counts messages).
 * (2) Consistency models: checks whether a history of reads/writes is sequentially
 *     consistent by searching all interleavings that respect each process's order.
 * Run: java dn_distributed_shared_memory.java
 */
import java.util.*;

class dn_distributed_shared_memory {
    // ---------- (1) write-invalidate DSM ----------
    static final int NODES = 3;
    static final Map<Integer, Integer> home = new HashMap<>();             // page -> value at the home node
    static final List<Map<Integer, Integer>> cache = new ArrayList<>();    // per-node read copies
    static final Map<Integer, Set<Integer>> copyset = new HashMap<>();     // page -> nodes holding copies
    static int messages = 0;

    static int read(int node, int page) {
        Map<Integer, Integer> c = cache.get(node);
        if (c.containsKey(page)) {
            System.out.printf("  N%d read  page %d -> %d (local copy, no messages)%n", node, page, c.get(page));
            return c.get(page);
        }
        messages += 2;                                                      // request + page transfer
        int v = home.getOrDefault(page, 0);
        c.put(page, v);
        copyset.computeIfAbsent(page, k -> new TreeSet<>()).add(node);
        System.out.printf("  N%d read  page %d -> %d (page fault: fetched, copyset %s)%n", node, page, v, copyset.get(page));
        return v;
    }

    static void write(int node, int page, int value) {
        Set<Integer> holders = copyset.getOrDefault(page, new TreeSet<>());
        int invalidated = 0;
        for (int other : holders) {
            if (other != node) {
                cache.get(other).remove(page);                              // INVALIDATE message + ack
                messages += 2;
                invalidated++;
            }
        }
        holders.clear();
        holders.add(node);
        copyset.put(page, holders);
        home.put(page, value);
        cache.get(node).put(page, value);
        messages += 1;                                                      // write-through to the home
        System.out.printf("  N%d write page %d = %d (invalidated %d copies)%n", node, page, value, invalidated);
    }

    // ---------- (2) sequential consistency checker ----------
    // An operation is "W x 1" or "R x 1"; each process's list is in program order.
    static boolean sequential(List<List<String>> procs, int[] pos, Map<String, Integer> mem, List<String> order) {
        boolean done = true;
        for (int p = 0; p < procs.size(); p++) {
            if (pos[p] == procs.get(p).size()) continue;
            done = false;
            String[] op = procs.get(p).get(pos[p]).split(" ");
            int v = Integer.parseInt(op[2]);
            if (op[0].equals("W")) {
                Integer old = mem.put(op[1], v);
                pos[p]++;
                order.add("P" + (p + 1) + ":" + String.join("", op));
                if (sequential(procs, pos, mem, order)) return true;
                order.remove(order.size() - 1);
                pos[p]--;
                if (old == null) mem.remove(op[1]); else mem.put(op[1], old);
            } else if (mem.getOrDefault(op[1], 0) == v) {                   // a read must see the latest write
                pos[p]++;
                order.add("P" + (p + 1) + ":" + String.join("", op));
                if (sequential(procs, pos, mem, order)) return true;
                order.remove(order.size() - 1);
                pos[p]--;
            }
        }
        return done;
    }

    static void check(String title, List<List<String>> procs) {
        List<String> order = new ArrayList<>();
        boolean ok = sequential(procs, new int[procs.size()], new HashMap<>(), order);
        System.out.println("  " + title + ": " + procs);
        System.out.println("    sequentially consistent? " + ok + (ok ? "  legal order " + order : ""));
    }

    public static void main(String[] args) {
        for (int i = 0; i < NODES; i++) cache.add(new HashMap<>());
        System.out.println("Write-invalidate DSM (single writer / multiple readers):");
        read(0, 7);
        read(1, 7);
        read(2, 7);
        write(1, 7, 42);
        read(0, 7);
        read(1, 7);
        write(2, 7, 99);
        read(0, 7);
        System.out.println("  total messages: " + messages);

        System.out.println("\nConsistency models (initial value of every variable is 0):");
        check("History A", Arrays.asList(
                Arrays.asList("W x 1"), Arrays.asList("W x 2"),
                Arrays.asList("R x 1", "R x 2"), Arrays.asList("R x 1", "R x 2")));
        check("History B", Arrays.asList(
                Arrays.asList("W x 1"), Arrays.asList("W x 2"),
                Arrays.asList("R x 2", "R x 1"), Arrays.asList("R x 1", "R x 2")));
        System.out.println("  History B is not sequentially consistent: P3 and P4 saw the two writes in");
        System.out.println("  different orders. It IS causally consistent, because the writes are concurrent.");
    }
}
