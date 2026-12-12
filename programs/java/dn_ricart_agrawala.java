/* Course: CSC478 Distributed Networking
 * Unit 6: Fault-tolerant distributed algorithms - distributed mutual exclusion (Ricart-Agrawala)
 * A process that wants the critical section (CS) multicasts REQUEST(timestamp, id) and enters
 * after a REPLY from all N-1 others. A process replies at once unless it is in the CS or
 * its own request has priority (smaller (ts, id)); deferred replies are sent on exit.
 * 2(N-1) messages per entry. Threads exchange messages through queues; the CS is checked.
 * Run: java dn_ricart_agrawala.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.atomic.AtomicInteger;

class dn_ricart_agrawala {
    static final int N = 4;
    static final int ROUNDS = 3;
    static final List<BlockingQueue<int[]>> net = new ArrayList<>();     // message = {type, ts, from}
    static final int REQUEST = 0, REPLY = 1, DONE = 2;
    static final AtomicInteger inCS = new AtomicInteger();                // must never exceed 1
    static final AtomicInteger messages = new AtomicInteger();
    static volatile boolean violation = false;

    static void send(int to, int type, int ts, int from) {
        messages.incrementAndGet();
        net.get(to).add(new int[] {type, ts, from});
    }

    static class Node extends Thread {
        final int id;
        int clock = 0;
        boolean requesting = false;
        int requestTs = 0;
        int replies = 0;
        final boolean[] deferred = new boolean[N];
        int finishedPeers = 0;

        Node(int id) { this.id = id; }

        // Handle one incoming message (called only by this node's thread)
        void handle(int[] m) {
            int type = m[0], ts = m[1], from = m[2];
            clock = Math.max(clock, ts) + 1;
            if (type == REQUEST) {
                boolean iHavePriority = requesting && (requestTs < ts || (requestTs == ts && id < from));
                if (iHavePriority) {
                    deferred[from] = true;                                 // answer later
                } else {
                    send(from, REPLY, ++clock, id);
                }
            } else if (type == REPLY) {
                replies++;
            } else {
                finishedPeers++;
            }
        }

        @Override
        public void run() {
            try {
                for (int round = 0; round < ROUNDS; round++) {
                    requesting = true;
                    requestTs = ++clock;
                    replies = 0;
                    for (int j = 0; j < N; j++) if (j != id) send(j, REQUEST, requestTs, id);
                    while (replies < N - 1) handle(net.get(id).take());   // wait, still answering others

                    // ---- critical section ----
                    if (inCS.incrementAndGet() != 1) violation = true;
                    System.out.printf("P%d enters CS (request ts=%d, round %d)%n", id, requestTs, round + 1);
                    Thread.sleep(20);
                    inCS.decrementAndGet();
                    // ---- exit: send the deferred replies ----
                    requesting = false;
                    for (int j = 0; j < N; j++) {
                        if (deferred[j]) {
                            deferred[j] = false;
                            send(j, REPLY, ++clock, id);
                        }
                    }
                }
                for (int j = 0; j < N; j++) if (j != id) send(j, DONE, ++clock, id);
                while (finishedPeers < N - 1) handle(net.get(id).take());  // keep replying until all finish
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }

    public static void main(String[] args) throws InterruptedException {
        for (int i = 0; i < N; i++) net.add(new LinkedBlockingQueue<>());
        Node[] nodes = new Node[N];
        for (int i = 0; i < N; i++) { nodes[i] = new Node(i); nodes[i].start(); }
        for (Node n : nodes) n.join();
        int entries = N * ROUNDS;
        int csMessages = messages.get() - N * (N - 1);                    // exclude the DONE messages
        System.out.println("CS entries: " + entries + ", mutual exclusion violated: " + violation);
        System.out.println("Messages for CS: " + csMessages + " = 2(N-1) x entries = " + 2 * (N - 1) * entries);
    }
}
