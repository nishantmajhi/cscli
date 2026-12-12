/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Divide and Conquer - Strassen's matrix multiplication
 * 7 recursive products instead of 8: T(n) = 7T(n/2) + O(n^2) = O(n^2.81),
 * compared with the classical O(n^3) triple loop for increasing n.
 * Run: java daa_strassen_matrix.java
 */
import java.util.Random;

class daa_strassen_matrix {
    static final int CUTOFF = 64;   // below this size use the classical algorithm

    static long[][] classical(long[][] A, long[][] B) {
        int n = A.length;
        long[][] C = new long[n][n];
        for (int i = 0; i < n; i++)
            for (int k = 0; k < n; k++)
                for (int j = 0; j < n; j++)
                    C[i][j] += A[i][k] * B[k][j];
        return C;
    }

    static long[][] add(long[][] A, long[][] B, int sign) {
        int n = A.length;
        long[][] C = new long[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++) C[i][j] = A[i][j] + sign * B[i][j];
        return C;
    }

    static long[][] sub(long[][] M, int r, int c, int h) {   // h x h block starting at (r, c)
        long[][] S = new long[h][h];
        for (int i = 0; i < h; i++) System.arraycopy(M[r + i], c, S[i], 0, h);
        return S;
    }

    static void put(long[][] C, long[][] S, int r, int c) {
        for (int i = 0; i < S.length; i++) System.arraycopy(S[i], 0, C[r + i], c, S.length);
    }

    static long[][] strassen(long[][] A, long[][] B) {   // n must be a power of 2
        int n = A.length;
        if (n <= CUTOFF) return classical(A, B);
        int h = n / 2;
        long[][] A11 = sub(A, 0, 0, h), A12 = sub(A, 0, h, h), A21 = sub(A, h, 0, h), A22 = sub(A, h, h, h);
        long[][] B11 = sub(B, 0, 0, h), B12 = sub(B, 0, h, h), B21 = sub(B, h, 0, h), B22 = sub(B, h, h, h);
        long[][] M1 = strassen(add(A11, A22, 1), add(B11, B22, 1));
        long[][] M2 = strassen(add(A21, A22, 1), B11);
        long[][] M3 = strassen(A11, add(B12, B22, -1));
        long[][] M4 = strassen(A22, add(B21, B11, -1));
        long[][] M5 = strassen(add(A11, A12, 1), B22);
        long[][] M6 = strassen(add(A21, A11, -1), add(B11, B12, 1));
        long[][] M7 = strassen(add(A12, A22, -1), add(B21, B22, 1));
        long[][] C = new long[n][n];
        put(C, add(add(M1, M4, 1), add(M7, M5, -1), 1), 0, 0);   // C11 = M1 + M4 - M5 + M7
        put(C, add(M3, M5, 1), 0, h);                            // C12 = M3 + M5
        put(C, add(M2, M4, 1), h, 0);                            // C21 = M2 + M4
        put(C, add(add(M1, M2, -1), add(M3, M6, 1), 1), h, h);   // C22 = M1 - M2 + M3 + M6
        return C;
    }

    static long[][] random(int n, Random r) {
        long[][] M = new long[n][n];
        for (long[] row : M) for (int j = 0; j < n; j++) row[j] = r.nextInt(10);
        return M;
    }

    static boolean equal(long[][] X, long[][] Y) {
        for (int i = 0; i < X.length; i++) if (!java.util.Arrays.equals(X[i], Y[i])) return false;
        return true;
    }

    public static void main(String[] args) {
        long[][] A = {{1, 3}, {7, 5}}, B = {{6, 8}, {4, 2}};
        // Show the 7 products for a 2x2 example (no cutoff)
        long m1 = (A[0][0] + A[1][1]) * (B[0][0] + B[1][1]), m2 = (A[1][0] + A[1][1]) * B[0][0];
        long m3 = A[0][0] * (B[0][1] - B[1][1]), m4 = A[1][1] * (B[1][0] - B[0][0]);
        long m5 = (A[0][0] + A[0][1]) * B[1][1], m6 = (A[1][0] - A[0][0]) * (B[0][0] + B[0][1]);
        long m7 = (A[0][1] - A[1][1]) * (B[1][0] + B[1][1]);
        System.out.println("2x2 example: A = [[1,3],[7,5]], B = [[6,8],[4,2]]");
        System.out.printf("C = [[%d, %d], [%d, %d]]  (expected [[18,14],[62,66]])%n%n",
                m1 + m4 - m5 + m7, m3 + m5, m2 + m4, m1 - m2 + m3 + m6);

        Random rnd = new Random(42);
        System.out.printf("%6s %16s %16s %8s%n", "n", "classical (ms)", "strassen (ms)", "equal");
        for (int n = 64; n <= 1024; n *= 2) {
            long[][] X = random(n, rnd), Y = random(n, rnd);
            long t0 = System.nanoTime();
            long[][] C1 = classical(X, Y);
            long t1 = System.nanoTime();
            long[][] C2 = strassen(X, Y);
            long t2 = System.nanoTime();
            System.out.printf("%6d %16.1f %16.1f %8s%n", n, (t1 - t0) / 1e6, (t2 - t1) / 1e6, equal(C1, C2));
        }
        System.out.println("Doubling n: classical time x8, Strassen about x7.");
    }
}
