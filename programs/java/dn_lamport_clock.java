/* Course: CSC478 Distributed Networking
 * Fault-tolerant distributed algorithms (Unit 6) rely on event ordering: Lamport logical clocks
 * Rules: before each local event or send, C = C + 1; a message carries C; on receive,
 * C = max(C, Cmsg) + 1. If a -> b (happened before) then C(a) < C(b). Ties are broken by
 * process id to get a total order. Three processes run as threads exchanging messages.
 * Run: java dn_lamport_clock.java
 */
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;

class dn_lamport_clock {
    static final class Msg {
        final int from;
        final int timestamp;
        final String text;

        Msg(int from, int timestamp, String text) {
            this.from = from;
            this.timestamp = timestamp;
            this.text = text;
        }
    }

    static final class Event {
        final int process;
        final int clock;
        final String what;

        Event(int process, int clock, String what) {
            this.process = process;
            this.clock = clock;
            this.what = what;
        }
    }

    static final List<Event> log = new ArrayList<>();
    static final List<BlockingQueue<Msg>> inbox = new ArrayList<>();

    static class Process extends Thread {
        final int id;
        int clock = 0;

        Process(int id) { this.id = id; }

        void record(String what) {
            synchronized (log) {
                log.add(new Event(id, clock, what));
            }
        }

        void local(String what) {
            clock++;                                         // rule 1
            record("local " + what);
        }

        void send(int to, String text) {
            clock++;                                         // sending is an event
            inbox.get(to).add(new Msg(id, clock, text));    // the timestamp travels with the message
            record("send '" + text + "' to P" + to);
        }

        void receive() throws InterruptedException {
            Msg m = inbox.get(id).take();
            clock = Math.max(clock, m.timestamp) + 1;        // rule 2
            record("recv '" + m.text + "' from P" + m.from + " (msg ts " + m.timestamp + ")");
        }

        @Override
        public void run() {
            try {
                switch (id) {
                    case 0:
                        local("a"); send(1, "m1"); local("b"); receive(); send(2, "m4");
                        break;
                    case 1:
                        receive(); local("c"); local("d"); send(2, "m2"); send(0, "m3");
                        break;
                    default:
                        local("e"); receive(); receive(); local("f");
                        break;
                }
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }
    }

    public static void main(String[] args) throws InterruptedException {
        Process[] ps = new Process[3];
        for (int i = 0; i < 3; i++) inbox.add(new LinkedBlockingQueue<>());
        for (int i = 0; i < 3; i++) { ps[i] = new Process(i); ps[i].start(); }
        for (Process p : ps) p.join();

        System.out.println("Events in real (log) order:");
        for (Event e : log) System.out.printf("  P%d  C=%2d  %s%n", e.process, e.clock, e.what);

        // Total order: sort by (Lamport time, process id)
        List<Event> total = new ArrayList<>(log);
        total.sort(Comparator.comparingInt((Event e) -> e.clock).thenComparingInt(e -> e.process));
        System.out.println("Total order by (clock, process id):");
        for (Event e : total) System.out.printf("  (%d,P%d) %s%n", e.clock, e.process, e.what);
        System.out.println("Note: C(a) < C(b) does NOT imply a -> b; vector clocks (dn_vector_clock.java) can tell.");
    }
}
