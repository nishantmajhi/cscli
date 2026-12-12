/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 7: Number Theoretic Algorithms - Chinese Remainder Theorem
 * Solves x = a_i (mod n_i) for pairwise coprime moduli: x = sum a_i m_i (m_i^-1 mod n_i)
 * mod N, where m_i = N / n_i. Uses extended Euclid for the inverses.
 * Run: java daa_chinese_remainder.java
 */
class daa_chinese_remainder {
    static long[] extendedEuclid(long a, long b) {
        if (b == 0) return new long[] {a, 1, 0};
        long[] r = extendedEuclid(b, a % b);
        return new long[] {r[0], r[2], r[1] - (a / b) * r[2]};
    }

    static long modInverse(long a, long n) {
        long[] r = extendedEuclid(a, n);
        if (r[0] != 1) throw new ArithmeticException(a + " has no inverse mod " + n);
        return Math.floorMod(r[1], n);
    }

    static long crt(long[] a, long[] n) {
        long N = 1;
        for (long ni : n) N *= ni;
        long x = 0;
        for (int i = 0; i < n.length; i++) {
            long mi = N / n[i];
            long ci = mi * modInverse(mi % n[i], n[i]);   // ci = 1 (mod n_i), 0 (mod n_j)
            x = (x + Math.floorMod(a[i], n[i]) * ci) % N;
            System.out.printf("  i=%d: m=%d, m^-1 mod %d = %d, c=%d%n", i + 1, mi, n[i], modInverse(mi % n[i], n[i]), ci);
        }
        return x;
    }

    public static void main(String[] args) {
        long[] a = {2, 3}, n = {5, 13};
        System.out.println("x = 2 (mod 5), x = 3 (mod 13):");
        System.out.println("x = " + crt(a, n) + " (mod 65)  (expected 42)\n");

        long[] a2 = {2, 3, 2}, n2 = {3, 5, 7};   // Sun Tzu's classic puzzle
        System.out.println("x = 2 (mod 3), x = 3 (mod 5), x = 2 (mod 7):");
        long x = crt(a2, n2);
        System.out.println("x = " + x + " (mod 105)  (expected 23)");
        System.out.println("Check: " + x % 3 + ", " + x % 5 + ", " + x % 7);
    }
}
