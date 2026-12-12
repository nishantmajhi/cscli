/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 7: Number Theoretic Algorithms - modular exponentiation (repeated squaring)
 * Computes a^b mod n with O(log b) multiplications instead of b - 1, and times both
 * for increasing exponent sizes.
 * Run: java daa_modular_exponentiation.java
 */
import java.math.BigInteger;

class daa_modular_exponentiation {
    static long mults;


    static long naive(long a, long b, long n) {      // b-1 multiplications
        long r = 1;
        for (long i = 0; i < b; i++) { r = r * a % n; mults++; }
        return r;
    }

    static long fastPow(long a, long b, long n) {    // right-to-left binary method
        long result = 1;
        a %= n;
        while (b > 0) {
            if ((b & 1) == 1) { result = result * a % n; mults++; }  // this bit is set
            a = a * a % n; mults++;                                      // square
            b >>= 1;
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println("7^560 mod 561 = " + fastPow(7, 560, 561) + " (561 is a Carmichael number, so 1)");
        System.out.println("2^100 mod 1000000007 = " + fastPow(2, 100, 1_000_000_007L)
                + "  (BigInteger check: " + BigInteger.TWO.modPow(BigInteger.valueOf(100), BigInteger.valueOf(1_000_000_007L)) + ")\n");

        long n = 1_000_003;   // modulus < 2^31 so products fit in a long
        System.out.printf("%14s %14s %12s %14s %12s%n", "exponent b", "naive mults", "naive (ms)", "fast mults", "fast (us)");
        for (long b = 1000; b <= 100_000_000L; b *= 10) {
            mults = 0;
            long t0 = System.nanoTime(); long r1 = naive(3, b, n); long t1 = System.nanoTime();
            long nm = mults;
            mults = 0;
            long t2 = System.nanoTime(); long r2 = fastPow(3, b, n); long t3 = System.nanoTime();
            if (r1 != r2) throw new AssertionError();
            System.out.printf("%14d %14d %12.2f %14d %12.2f%n", b, nm, (t1 - t0) / 1e6, mults, (t3 - t2) / 1e3);
        }
    }
}
