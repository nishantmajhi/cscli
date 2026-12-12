/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 6: Backtracking - N-queens problem
 * Place queens row by row; backtrack when a column or diagonal is attacked.
 * Prints one solution board for n = 8 and counts solutions/nodes/time for n = 4..13.
 * Run: java daa_n_queens.java
 */
class daa_n_queens {
    static int n;
    static int[] col;              // col[r] = column of queen in row r
    static boolean[] usedCol, diag1, diag2;
    static long solutions, nodes;
    static int[] firstSolution;

    static void place(int r) {
        nodes++;
        if (r == n) {
            if (solutions++ == 0) firstSolution = col.clone();
            return;
        }
        for (int c = 0; c < n; c++) {
            if (usedCol[c] || diag1[r + c] || diag2[r - c + n - 1]) continue;   // bounding function
            col[r] = c;
            usedCol[c] = diag1[r + c] = diag2[r - c + n - 1] = true;
            place(r + 1);
            usedCol[c] = diag1[r + c] = diag2[r - c + n - 1] = false;           // backtrack
        }
    }

    static void solve(int size) {
        n = size;
        col = new int[n];
        usedCol = new boolean[n];
        diag1 = new boolean[2 * n - 1];
        diag2 = new boolean[2 * n - 1];
        solutions = nodes = 0;
        place(0);
    }

    public static void main(String[] args) {
        solve(8);
        System.out.println("First solution for 8 queens:");
        for (int r = 0; r < 8; r++) {
            StringBuilder sb = new StringBuilder("  ");
            for (int c = 0; c < 8; c++) sb.append(firstSolution[r] == c ? "Q " : ". ");
            System.out.println(sb);
        }
        System.out.printf("%n%4s %12s %14s %12s%n", "n", "solutions", "nodes visited", "time (ms)");
        for (int s = 4; s <= 13; s++) {
            long t0 = System.nanoTime();
            solve(s);
            long t1 = System.nanoTime();
            System.out.printf("%4d %12d %14d %12.2f%n", s, solutions, nodes, (t1 - t0) / 1e6);
        }
        System.out.println("Nodes grow exponentially, but far fewer than the n^n placements of brute force.");
    }
}
