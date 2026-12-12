/* Course: CSC478 Distributed Networking
 * Unit 6: Failure classification and fault tolerance - a heartbeat failure detector
 * Worker nodes (threads) send heartbeats every 100 ms over UDP to a monitor. If no
 * heartbeat arrives within the timeout the monitor SUSPECTS the node (crash failure);
 * a node that only becomes slow (timing failure) is suspected and later trusted again.
 * Run: java dn_heartbeat_failure_detector.java   (takes about 3 seconds)
 */
import java.io.IOException;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.ConcurrentHashMap;

class dn_heartbeat_failure_detector {
    static final long PERIOD = 100;            // heartbeat interval (ms)
    static final long TIMEOUT = 350;           // suspect after this much silence (ms)

    // behaviour: "ok", "crash" (stops at 1000 ms), "slow" (pauses 600 ms at 1200 ms)
    static Thread worker(String name, String behaviour, InetSocketAddress monitor, long start) {
        Thread t = new Thread(() -> {
            try (DatagramSocket s = new DatagramSocket()) {
                while (true) {
                    long now = System.currentTimeMillis() - start;
                    if (now > 2800) break;
                    if (behaviour.equals("crash") && now > 1000) break;            // crash failure
                    if (behaviour.equals("slow") && now > 1200 && now < 1800) {    // timing failure
                        Thread.sleep(PERIOD);
                        continue;
                    }
                    byte[] b = name.getBytes(StandardCharsets.UTF_8);
                    s.send(new DatagramPacket(b, b.length, monitor));
                    Thread.sleep(PERIOD);
                }
            } catch (IOException | InterruptedException e) {
                // stop
            }
        });
        t.start();
        return t;
    }

    public static void main(String[] args) throws Exception {
        DatagramSocket monitorSocket = new DatagramSocket(0, InetAddress.getLoopbackAddress());
        monitorSocket.setSoTimeout(50);
        InetSocketAddress addr = (InetSocketAddress) monitorSocket.getLocalSocketAddress();
        long start = System.currentTimeMillis();
        Map<String, Long> lastHeard = new ConcurrentHashMap<>();
        Map<String, Boolean> suspected = new TreeMap<>();

        Thread[] ws = {worker("node-A", "ok", addr, start), worker("node-B", "crash", addr, start),
                       worker("node-C", "slow", addr, start)};

        byte[] buf = new byte[64];
        while (System.currentTimeMillis() - start < 3000) {
            try {
                DatagramPacket p = new DatagramPacket(buf, buf.length);
                monitorSocket.receive(p);
                lastHeard.put(new String(p.getData(), 0, p.getLength(), StandardCharsets.UTF_8), System.currentTimeMillis());
            } catch (SocketTimeoutException e) {
                // no heartbeat in the last 50 ms; just check the timers
            }
            long now = System.currentTimeMillis();
            for (Map.Entry<String, Long> e : lastHeard.entrySet()) {
                boolean silent = now - e.getValue() > TIMEOUT;
                Boolean before = suspected.put(e.getKey(), silent);
                if (before != null && before != silent) {
                    System.out.printf("t=%4d ms  %s %s%n", now - start, e.getKey(),
                            silent ? "SUSPECTED (no heartbeat for " + (now - e.getValue()) + " ms)" : "trusted again (heartbeat resumed)");
                } else if (before == null) {
                    System.out.printf("t=%4d ms  %s first heartbeat%n", now - start, e.getKey());
                }
            }
        }
        for (Thread w : ws) w.join();
        monitorSocket.close();
        System.out.println("Final view: " + suspected + " (true = suspected)");
        System.out.println("A timeout detector cannot tell a crashed node from a slow one (node-C was only slow).");
    }
}
