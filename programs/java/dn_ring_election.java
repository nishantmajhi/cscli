/* Course: CSC478 Distributed Networking
 * Unit 6: Fault-tolerant distributed algorithms - ring election (Chang-Roberts style)
 * Processes on a logical ring pass an ELECTION message collecting the ids of live
 * processes (crashed ones are skipped). When it returns to the initiator, the highest id
 * is the coordinator and a COORDINATOR message goes round once more.
 * Run: java dn_ring_election.java
 */
import java.util.ArrayList;
import java.util.List;

class dn_ring_election {
    static int nextAlive(int i, int[] ids, boolean[] alive) {
        int j = (i + 1) % ids.length;
        while (!alive[j]) j = (j + 1) % ids.length;          // skip crashed processes
        return j;
    }

    static void election(int[] ids, boolean[] alive, int initiator) {
        System.out.println("Ring (position:id): " + ring(ids, alive) + ", initiator id " + ids[initiator]);
        int messages = 0;
        List<Integer> collected = new ArrayList<>();
        collected.add(ids[initiator]);
        int pos = nextAlive(initiator, ids, alive);
        while (pos != initiator) {
            messages++;
            collected.add(ids[pos]);
            System.out.println("  ELECTION " + collected + " arrives at id " + ids[pos]);
            pos = nextAlive(pos, ids, alive);
        }
        messages++;                                          // back to the initiator
        int coordinator = collected.stream().max(Integer::compare).get();
        System.out.println("  message returns to initiator; highest id = " + coordinator);
        int p = nextAlive(initiator, ids, alive);
        while (p != initiator) {
            messages++;
            p = nextAlive(p, ids, alive);
        }
        messages++;
        System.out.println("  COORDINATOR(" + coordinator + ") circulated once; total messages = " + messages
                + " (2 x " + collected.size() + " live processes)\n");
    }

    static String ring(int[] ids, boolean[] alive) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < ids.length; i++) {
            sb.append(i).append(':').append(ids[i]).append(alive[i] ? "" : "(down)").append(' ');
        }
        return sb.toString().trim();
    }

    public static void main(String[] args) {
        int[] ids = {3, 17, 8, 25, 11, 6};
        election(ids, new boolean[] {true, true, true, false, true, true}, 0);   // id 25 (old coordinator) is down
        election(ids, new boolean[] {true, true, true, false, true, true}, 4);   // a different initiator, same result
        election(ids, new boolean[] {true, false, true, false, true, true}, 2);  // 17 also down -> 11 wins
    }
}
