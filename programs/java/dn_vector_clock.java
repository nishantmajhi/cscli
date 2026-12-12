/* Course: CSC478 Distributed Networking
 * Event ordering for distributed algorithms (Units 3 and 6): vector clocks
 * Each process keeps a vector V; on a local event or send V[i]++; a message carries V;
 * on receive V = max(V, Vmsg) element-wise, then V[i]++. Then a -> b iff V(a) < V(b),
 * and events with incomparable vectors are concurrent (a || b). Deterministic replay.
 * Run: java dn_vector_clock.java
 */
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

class dn_vector_clock {
    static final int N = 3;
    static final int[][] clocks = new int[N][N];
    static final Map<String, int[]> events = new LinkedHashMap<>();   // event name -> timestamp
    static final Map<String, int[]> inFlight = new LinkedHashMap<>(); // message name -> timestamp

    static void local(int p, String name) {
        clocks[p][p]++;
        events.put(name, clocks[p].clone());
    }

    static void send(int p, String name, String msg) {
        clocks[p][p]++;
        events.put(name, clocks[p].clone());
        inFlight.put(msg, clocks[p].clone());
    }

    static void receive(int p, String name, String msg) {
        int[] ts = inFlight.remove(msg);
        for (int k = 0; k < N; k++) clocks[p][k] = Math.max(clocks[p][k], ts[k]);
        clocks[p][p]++;
        events.put(name, clocks[p].clone());
    }

    static boolean lessEq(int[] a, int[] b) {
        for (int k = 0; k < N; k++) if (a[k] > b[k]) return false;
        return true;
    }

    static String relation(int[] a, int[] b) {
        if (Arrays.equals(a, b)) return "=";
        if (lessEq(a, b)) return "->";          // a happened before b
        if (lessEq(b, a)) return "<-";          // b happened before a
        return "||";                            // concurrent
    }

    public static void main(String[] args) {
        // P0: a, send m1, b, recv m3      P1: recv m1, c, send m2      P2: d, recv m2, send m3
        local(0, "a");
        send(0, "s1", "m1");
        local(2, "d");
        receive(1, "r1", "m1");
        local(0, "b");
        local(1, "c");
        send(1, "s2", "m2");
        receive(2, "r2", "m2");
        send(2, "s3", "m3");
        receive(0, "r3", "m3");

        System.out.println("Vector timestamps:");
        for (Map.Entry<String, int[]> e : events.entrySet()) {
            System.out.printf("  %-3s %s%n", e.getKey(), Arrays.toString(e.getValue()));
        }

        List<String> names = new ArrayList<>(events.keySet());
        System.out.println("Relations (-> happened before, || concurrent):");
        System.out.print("      ");
        for (String n : names) System.out.printf("%4s", n);
        System.out.println();
        for (String a : names) {
            System.out.printf("  %-4s", a);
            for (String b : names) System.out.printf("%4s", relation(events.get(a), events.get(b)));
            System.out.println();
        }
        System.out.println("Example: b " + relation(events.get("b"), events.get("c")) + " c (concurrent), "
                + "a " + relation(events.get("a"), events.get("r3")) + " r3 (causal chain a -> s1 -> r1 -> c -> s2 -> r2 -> s3 -> r3)");
    }
}
