/* Course: CSC478 Distributed Networking
 * Unit 6: Distributed mutual exclusion - token ring algorithm, and token loss recovery
 * Processes form a logical ring; a single TOKEN circulates and only its holder may enter
 * the critical section. If the token is lost (holder crashes), a timeout detects it and
 * a new token is regenerated (here by the lowest live id), skipping the crashed process.
 * Run: java dn_token_ring_mutex.java   (deterministic simulation)
 */
import java.util.ArrayDeque;
import java.util.Arrays;
import java.util.Deque;

class dn_token_ring_mutex {
    public static void main(String[] args) {
        int n = 5;
        boolean[] alive = new boolean[n];
        Arrays.fill(alive, true);
        // Requests to enter the CS: process -> number of times it still wants in
        int[] wants = {1, 0, 2, 1, 0};
        Deque<String> cs = new ArrayDeque<>();
        int holder = 0;
        int hops = 0;
        int lastSeen = 0;                 // time the token was last seen (for loss detection)
        final int TIMEOUT = 2 * n;

        for (int time = 1; time <= 40; time++) {
            if (time == 9) {              // fault injection: the token holder crashes
                System.out.println("t=" + time + ": P" + holder + " CRASHES while holding the token");
                alive[holder] = false;
                holder = -1;              // token lost
                wants[2] = 1;             // new requests keep arriving
                wants[4] = 1;
            }
            if (holder == -1) {
                if (time - lastSeen > TIMEOUT) {
                    int newHolder = 0;
                    while (!alive[newHolder]) newHolder++;
                    holder = newHolder;
                    lastSeen = time;
                    System.out.println("t=" + time + ": token timeout -> P" + holder + " regenerates the token");
                }
                continue;
            }
            lastSeen = time;
            if (wants[holder] > 0) {      // use the token
                wants[holder]--;
                cs.add("P" + holder + "@t" + time);
                System.out.println("t=" + time + ": P" + holder + " has the token and ENTERS the critical section");
            }
            // pass the token to the next live process in the ring
            int next = (holder + 1) % n;
            while (!alive[next]) next = (next + 1) % n;
            holder = next;
            hops++;
            if (Arrays.stream(wants).allMatch(w -> w == 0) && time > 12) break;
        }
        System.out.println("CS entries in order: " + cs);
        System.out.println("Token passes: " + hops + " (the token circulates even when nobody needs it)");
        System.out.println("Only one token exists, so at most one process is ever in the CS.");
    }
}
