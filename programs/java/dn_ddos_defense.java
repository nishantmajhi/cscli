/* Course: CSC478 Distributed Networking
 * Unit 7: Security - DDoS attacks and active/passive defence (simulation)
 * A server receives traffic from 50 legitimate clients and, from t = 20 s, from a botnet.
 * Defences: (1) per-source token-bucket rate limiting, (2) SYN-flood detection by counting
 * half-open connections per source, then blocking (filtering) the offenders. Prints how
 * much legitimate traffic is served with and without the defences.
 * Run: java dn_ddos_defense.java
 */
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Random;
import java.util.Set;

class dn_ddos_defense {
    // Token bucket: 'rate' tokens per second, at most 'burst' saved; each request costs 1
    static final class TokenBucket {
        double tokens;
        final double rate;
        final double burst;
        double lastTime;

        TokenBucket(double rate, double burst) {
            this.rate = rate;
            this.burst = burst;
            this.tokens = burst;
        }

        boolean allow(double now) {
            tokens = Math.min(burst, tokens + (now - lastTime) * rate);
            lastTime = now;
            if (tokens >= 1) {
                tokens--;
                return true;
            }
            return false;
        }
    }

    static void simulate(boolean defended) {
        Random rnd = new Random(2024);
        final int capacity = 500;                          // requests the server can serve per second
        Map<String, TokenBucket> buckets = new HashMap<>();
        Map<String, Integer> halfOpen = new HashMap<>();
        Set<String> blocked = new HashSet<>();
        long legitSent = 0, legitServed = 0, attackServed = 0;

        for (int second = 0; second < 40; second++) {
            int servedThisSecond = 0;
            halfOpen.clear();
            for (int slot = 0; slot < 100; slot++) {          // 10 ms slots
                double now = second + slot / 100.0;
                // legitimate clients: about 2 requests per second each, complete handshakes
                for (int c = 0; c < 50; c++) {
                    if (rnd.nextDouble() < 0.02) {
                        legitSent++;
                        String src = "10.0.0." + c;
                        if (defended && (blocked.contains(src) || !buckets.computeIfAbsent(src, k -> new TokenBucket(5, 10)).allow(now))) continue;
                        if (servedThisSecond < capacity) { servedThisSecond++; legitServed++; }
                    }
                }
                // botnet: 200 bots, each sending SYNs fast and never completing the handshake
                if (second >= 20) {
                    for (int b = 0; b < 200; b++) {
                        String src = "66.6." + (b / 250) + "." + (b % 250);
                        if (defended) {
                            if (blocked.contains(src)) continue;                       // filtered at the edge
                            int h = halfOpen.merge(src, 1, Integer::sum);
                            if (h > 20) { blocked.add(src); continue; }                // SYN-flood detection
                            if (!buckets.computeIfAbsent(src, k -> new TokenBucket(5, 10)).allow(now)) continue;
                        }
                        if (servedThisSecond < capacity) { servedThisSecond++; attackServed++; }
                    }
                }
            }
        }
        System.out.printf("%-18s legit sent %6d, legit served %6d (%.1f%%), attack requests served %7d, sources blocked %d%n",
                defended ? "WITH defences:" : "WITHOUT defences:", legitSent, legitServed,
                100.0 * legitServed / legitSent, attackServed, blocked.size());
    }

    public static void main(String[] args) {
        simulate(false);
        simulate(true);
        System.out.println("Passive defences (over-provisioning, filtering lists) absorb or drop traffic;");
        System.out.println("active defences detect the attack (here: half-open counts) and react (block sources).");
    }
}
