/* Course: CSC478 Distributed Networking
 * Unit 6: Fault-tolerant distributed algorithms - Byzantine agreement, Lamport's OM(m)
 * A commander sends an order to n-1 lieutenants; up to m of all n generals are traitors
 * that send arbitrary values. OM(m) reaches agreement when n >= 3m + 1: every loyal
 * lieutenant decides the same order (the commander's if the commander is loyal).
 * Run: java dn_byzantine_generals.java
 */
import java.util.*;

class dn_byzantine_generals {
    static final int ATTACK = 1, RETREAT = 0;
    static boolean[] traitor;
    static int messages;

    // What 'from' tells 'to' when it should relay 'value'; traitors lie depending on the receiver
    static int send(int from, int to, int value) {
        messages++;
        if (!traitor[from]) return value;
        return to % 2 == 1 ? 1 - value : value;     // a traitor lies to every odd-numbered general
    }

    static int majority(List<Integer> votes) {
        int attack = 0;
        for (int v : votes) if (v == ATTACK) attack++;
        return attack * 2 > votes.size() ? ATTACK : RETREAT;     // ties -> RETREAT (default)
    }

    // OM(m): returns the value each general in 'lieutenants' decides
    static Map<Integer, Integer> om(int m, int commander, int value, List<Integer> lieutenants) {
        Map<Integer, Integer> received = new HashMap<>();
        for (int l : lieutenants) received.put(l, send(commander, l, value));
        if (m == 0) return received;
        // each lieutenant acts as commander in OM(m-1) for the others
        Map<Integer, List<Integer>> votes = new HashMap<>();
        for (int l : lieutenants) votes.put(l, new ArrayList<>(Collections.singletonList(received.get(l))));
        for (int j : lieutenants) {
            List<Integer> others = new ArrayList<>(lieutenants);
            others.remove(Integer.valueOf(j));
            Map<Integer, Integer> sub = om(m - 1, j, received.get(j), others);
            for (int i : others) votes.get(i).add(sub.get(i));
        }
        Map<Integer, Integer> decision = new HashMap<>();
        for (int l : lieutenants) decision.put(l, majority(votes.get(l)));
        return decision;
    }

    static void run(int n, int m, int commanderOrder, int... traitors) {
        traitor = new boolean[n];
        for (int t : traitors) traitor[t] = true;
        messages = 0;
        List<Integer> lieutenants = new ArrayList<>();
        for (int i = 1; i < n; i++) lieutenants.add(i);
        Map<Integer, Integer> d = om(m, 0, commanderOrder, lieutenants);
        Set<Integer> loyalDecisions = new TreeSet<>();
        StringBuilder sb = new StringBuilder();
        for (int l : lieutenants) {
            sb.append(" L").append(l).append(traitor[l] ? "(T)" : "").append('=').append(d.get(l) == ATTACK ? "attack" : "retreat");
            if (!traitor[l]) loyalDecisions.add(d.get(l));
        }
        boolean agreement = loyalDecisions.size() == 1;
        boolean validity = traitor[0] || loyalDecisions.equals(Collections.singleton(commanderOrder));
        System.out.printf("n=%d m=%d commander%s orders %s, traitors %s%n  decisions:%s%n  agreement=%b validity=%b messages=%d (n >= 3m+1: %b)%n%n",
                n, m, traitor[0] ? "(T)" : "", commanderOrder == ATTACK ? "attack" : "retreat", Arrays.toString(traitors),
                sb, agreement, validity, messages, n >= 3 * m + 1);
    }

    public static void main(String[] args) {
        run(4, 1, ATTACK, 3);            // one traitorous lieutenant: loyal ones agree on attack
        run(4, 1, ATTACK, 0);            // traitorous commander: loyal lieutenants still agree
        run(3, 1, ATTACK, 2);            // n = 3 < 3m+1: agreement can fail
        run(7, 2, RETREAT, 2, 5);        // two traitors need n >= 7
    }
}
