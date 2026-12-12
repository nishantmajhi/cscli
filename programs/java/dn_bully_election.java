/* Course: CSC478 Distributed Networking
 * Unit 6: Fault-tolerant distributed algorithms - the Bully election algorithm
 * When a process notices the coordinator has failed it sends ELECTION to all higher ids;
 * any live higher process answers OK and takes over the election; a process with no live
 * higher process becomes coordinator and sends COORDINATOR to everyone. The highest live
 * id always wins. Message counts are printed for each scenario.
 * Run: java dn_bully_election.java
 */
import java.util.Arrays;

class dn_bully_election {
    static int messages;

    static int elect(boolean[] alive, int starter, String indent) {
        int n = alive.length;
        System.out.println(indent + "P" + starter + " starts an election");
        boolean someoneAnswered = false;
        for (int j = starter + 1; j < n; j++) {
            messages++;                                          // ELECTION message
            System.out.print(indent + "  P" + starter + " -> P" + j + ": ELECTION");
            if (alive[j]) {
                messages++;                                      // OK message
                System.out.println(", P" + j + " replies OK");
                someoneAnswered = true;
            } else {
                System.out.println(" (no answer: crashed)");
            }
        }
        if (!someoneAnswered) {
            for (int j = 0; j < n; j++) {
                if (j != starter && alive[j]) messages++;         // COORDINATOR messages
            }
            System.out.println(indent + "P" + starter + " wins and announces COORDINATOR to all live processes");
            return starter;
        }
        // Each live higher process holds its own election; the result is the same, so we
        // follow the lowest one that answered (the "bully" chain).
        for (int j = starter + 1; j < n; j++) {
            if (alive[j]) return elect(alive, j, indent + "  ");
        }
        return starter;   // not reached
    }

    static void scenario(String title, boolean[] alive, int starter) {
        messages = 0;
        System.out.println("=== " + title + " alive=" + Arrays.toString(alive));
        int c = elect(alive, starter, "");
        System.out.println("New coordinator: P" + c + ", messages: " + messages + "\n");
    }

    public static void main(String[] args) {
        // 6 processes P0..P5; the old coordinator P5 has crashed
        scenario("P5 crashed, P1 notices", new boolean[] {true, true, true, true, true, false}, 1);
        scenario("P5 and P4 crashed, P0 notices (worst case: lowest id starts)", new boolean[] {true, true, true, true, false, false}, 0);
        scenario("P5 crashed, P4 notices (best case)", new boolean[] {true, true, true, true, true, false}, 4);
        System.out.println("Worst case O(n^2) messages (lowest process starts), best case n-2 COORDINATOR messages.");
    }
}
