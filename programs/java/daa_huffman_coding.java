/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 4: Huffman Coding - prefix codes and the greedy Huffman algorithm
 * Builds the optimal prefix code with a min-priority queue (O(n log n)), encodes and
 * decodes a message, and times code construction for increasing alphabet size.
 * Run: java daa_huffman_coding.java
 */
import java.util.Map;
import java.util.PriorityQueue;
import java.util.Random;
import java.util.TreeMap;

class daa_huffman_coding {
    static class Node implements Comparable<Node> {
        final int freq;
        final char symbol;          // meaningful only for leaves
        final Node left, right;

        Node(char symbol, int freq) { this(symbol, freq, null, null); }
        Node(char symbol, int freq, Node left, Node right) {
            this.symbol = symbol; this.freq = freq; this.left = left; this.right = right;
        }
        boolean isLeaf() { return left == null; }
        public int compareTo(Node o) { return Integer.compare(freq, o.freq); }
    }

    static Node buildTree(Map<Character, Integer> freq) {
        PriorityQueue<Node> pq = new PriorityQueue<>();
        for (Map.Entry<Character, Integer> e : freq.entrySet()) pq.add(new Node(e.getKey(), e.getValue()));
        if (pq.size() == 1) pq.add(new Node('\0', 0));       // edge case: one symbol
        while (pq.size() > 1) {                                // n-1 merges
            Node x = pq.poll(), y = pq.poll();                 // two least frequent
            pq.add(new Node('\0', x.freq + y.freq, x, y));
        }
        return pq.poll();
    }

    static void assignCodes(Node n, String prefix, Map<Character, String> codes) {
        if (n.isLeaf()) { codes.put(n.symbol, prefix); return; }
        assignCodes(n.left, prefix + "0", codes);
        assignCodes(n.right, prefix + "1", codes);
    }

    static String decode(Node root, String bits) {
        StringBuilder out = new StringBuilder();
        Node cur = root;
        for (char b : bits.toCharArray()) {
            cur = (b == '0') ? cur.left : cur.right;
            if (cur.isLeaf()) { out.append(cur.symbol); cur = root; }
        }
        return out.toString();
    }

    public static void main(String[] args) {
        // CLRS example frequencies (in thousands)
        Map<Character, Integer> freq = new TreeMap<>(Map.of('a', 45, 'b', 13, 'c', 12, 'd', 16, 'e', 9, 'f', 5));
        Node root = buildTree(freq);
        Map<Character, String> codes = new TreeMap<>();
        assignCodes(root, "", codes);
        int bits = 0;
        for (char c : codes.keySet()) {
            System.out.printf("  %c  freq=%2d  code=%s%n", c, freq.get(c), codes.get(c));
            bits += freq.get(c) * codes.get(c).length();
        }
        System.out.println("Total bits = " + bits + " (fixed 3-bit code needs " + 3 * 100 + ")");

        String msg = "abacabadfe";
        StringBuilder enc = new StringBuilder();
        for (char c : msg.toCharArray()) enc.append(codes.get(c));
        System.out.println("Encode \"" + msg + "\" -> " + enc);
        System.out.println("Decode back      -> \"" + decode(root, enc.toString()) + "\"\n");

        Random rnd = new Random(42);
        System.out.printf("%10s %16s%n", "symbols n", "build (ms)");
        for (int n = 1 << 12; n <= 1 << 18; n <<= 1) {
            PriorityQueue<Node> dummy = new PriorityQueue<>();
            long t0 = System.nanoTime();
            for (int i = 0; i < n; i++) dummy.add(new Node((char) i, 1 + rnd.nextInt(1000)));
            while (dummy.size() > 1) {
                Node x = dummy.poll(), y = dummy.poll();
                dummy.add(new Node('\0', x.freq + y.freq, x, y));
            }
            long t1 = System.nanoTime();
            System.out.printf("%10d %16.2f%n", n, (t1 - t0) / 1e6);
        }
    }
}
