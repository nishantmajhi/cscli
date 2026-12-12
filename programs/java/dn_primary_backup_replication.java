/* Course: CSC478 Distributed Networking
 * Unit 6: Replication schemes - passive (primary-backup) replication with failover
 * Clients send writes to the primary, which applies them and forwards them in order to
 * every backup before acknowledging (synchronous replication). When the primary crashes
 * the backup with the highest id is promoted and no acknowledged write is lost.
 * Also shows active replication: every replica executes every request (state machine).
 * Run: java dn_primary_backup_replication.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

class dn_primary_backup_replication {
    static class Replica {
        final int id;
        boolean alive = true;
        final Map<String, Integer> store = new TreeMap<>();
        long lastSeq = 0;

        Replica(int id) { this.id = id; }

        void apply(long seq, String key, int value) {
            if (seq != lastSeq + 1) throw new IllegalStateException("gap in update stream at R" + id);
            store.put(key, value);
            lastSeq = seq;
        }
    }

    static class ReplicatedStore {
        final List<Replica> replicas = new ArrayList<>();
        Replica primary;
        long seq = 0;

        ReplicatedStore(int n) {
            for (int i = 0; i < n; i++) replicas.add(new Replica(i));
            primary = replicas.get(0);
        }

        // Write: primary applies, forwards to all live backups, then acknowledges the client
        boolean write(String key, int value) {
            if (!primary.alive) failover();
            long s = ++seq;
            primary.apply(s, key, value);
            int acks = 1;
            for (Replica r : replicas) {
                if (r != primary && r.alive) {
                    r.apply(s, key, value);
                    acks++;
                }
            }
            System.out.printf("  write %s=%d (seq %d) by primary R%d, replicated to %d replica(s), ACK%n",
                    key, value, s, primary.id, acks);
            return true;
        }

        Integer read(String key) {
            if (!primary.alive) failover();
            return primary.store.get(key);                  // reads also go to the primary: consistent
        }

        void failover() {
            Replica best = null;
            for (Replica r : replicas) {
                if (r.alive && (best == null || r.lastSeq > best.lastSeq || (r.lastSeq == best.lastSeq && r.id > best.id))) {
                    best = r;
                }
            }
            System.out.println("  !! primary R" + primary.id + " is down; failover elects R" + best.id
                    + " (has updates up to seq " + best.lastSeq + ")");
            primary = best;
        }
    }

    public static void main(String[] args) {
        System.out.println("Passive (primary-backup) replication with 3 replicas:");
        ReplicatedStore db = new ReplicatedStore(3);
        db.write("balance:ram", 1000);
        db.write("balance:sita", 500);
        db.replicas.get(1).alive = false;                   // a backup crashes: writes continue
        System.out.println("  backup R1 crashed");
        db.write("balance:ram", 1200);
        db.replicas.get(0).alive = false;                   // now the primary crashes
        System.out.println("  primary R0 crashed");
        System.out.println("  read balance:ram -> " + db.read("balance:ram") + " (no acknowledged write lost)");
        db.write("balance:hari", 300);
        for (Replica r : db.replicas) {
            System.out.println("  R" + r.id + (r.alive ? " up  " : " down") + " seq=" + r.lastSeq + " " + r.store);
        }

        // Active replication: all replicas execute the same deterministic commands in the same order
        System.out.println("\nActive replication (state machine approach), one replica gives a wrong answer:");
        int[] state = new int[3];
        String[] commands = {"+5", "*3", "-4", "*2"};
        for (String c : commands) {
            for (int i = 0; i < 3; i++) {
                int v = Integer.parseInt(c.substring(1));
                state[i] = c.charAt(0) == '+' ? state[i] + v : c.charAt(0) == '-' ? state[i] - v : state[i] * v;
            }
        }
        state[2] += 7;                                      // a faulty replica (e.g. memory error)
        Map<Integer, Integer> votes = new TreeMap<>();
        for (int s : state) votes.merge(s, 1, Integer::sum);
        int majority = votes.entrySet().stream().max(Map.Entry.comparingByValue()).get().getKey();
        System.out.println("  replica results " + java.util.Arrays.toString(state) + " -> majority vote = " + majority
                + " (expected ((0+5)*3-4)*2 = 22)");
    }
}
