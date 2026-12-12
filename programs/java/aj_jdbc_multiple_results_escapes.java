/* Course: CSC409 Advanced Java Programming
 * Unit 4: JDBC - Multiple Results and SQL Escapes
 * execute() returns true for a ResultSet and false for an update count; a statement (or
 * stored procedure) can produce several of them, read with getMoreResults(). JDBC escape
 * syntax {d ...}, {ts ...}, {fn ...} and LIKE ... {escape ...} is translated by the driver.
 * Run: java -cp h2-2.2.224.jar aj_jdbc_multiple_results_escapes.java
 * (MySQL: use the commented URL, which needs allowMultiQueries=true for several statements)
 */
import java.sql.*;

class aj_jdbc_multiple_results_escapes {
    static final String URL = "jdbc:h2:mem:escapes;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/test?allowMultiQueries=true"
    static final String USER = "sa";
    static final String PASSWORD = "";

    // The general loop for reading every result of execute()
    static void processAll(Statement st, String sql) throws SQLException {
        boolean isResultSet = st.execute(sql);
        int count = 0;
        while (true) {
            if (isResultSet) {
                try (ResultSet rs = st.getResultSet()) {
                    StringBuilder sb = new StringBuilder("  result " + (++count) + ": rows");
                    while (rs.next()) {
                        sb.append(" [").append(rs.getString(1)).append(']');
                    }
                    System.out.println(sb);
                }
            } else {
                int updates = st.getUpdateCount();
                if (updates == -1) {
                    break;                                  // no more results
                }
                System.out.println("  result " + (++count) + ": update count " + updates);
            }
            isResultSet = st.getMoreResults();
        }
    }

    public static void main(String[] args) throws SQLException {
        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
             Statement st = con.createStatement()) {
            st.executeUpdate("CREATE TABLE item (code VARCHAR(10), name VARCHAR(30), added DATE)");

            // The same loop handles any mix of results. H2 returns one result per execute();
            // MySQL with allowMultiQueries=true would return both from a single call:
            //   processAll(st, "INSERT ...; SELECT name FROM item");
            System.out.println("execute() with an update and then a query:");
            processAll(st, "INSERT INTO item VALUES ('A_1', 'pen', DATE '2024-01-15'), ('A1', 'pencil', DATE '2024-03-02')");
            processAll(st, "SELECT name FROM item ORDER BY name");

            // Several statements in one batch: one update count per statement
            st.addBatch("INSERT INTO item VALUES ('B2', 'eraser', DATE '2024-05-20')");
            st.addBatch("UPDATE item SET name = UPPER(name) WHERE code LIKE 'A%'");
            st.addBatch("DELETE FROM item WHERE code = 'nothing'");
            int[] counts = st.executeBatch();
            System.out.print("Batch update counts:");
            for (int c : counts) {
                System.out.print(" " + c);
            }
            System.out.println();

            System.out.println("SQL escapes:");
            // Date escape {d 'yyyy-mm-dd'} works the same on every database
            try (ResultSet rs = st.executeQuery("SELECT name FROM item WHERE added > {d '2024-02-01'} ORDER BY added")) {
                while (rs.next()) {
                    System.out.println("  added after 2024-02-01: " + rs.getString(1));
                }
            }
            // Scalar function escape {fn ...}
            try (ResultSet rs = st.executeQuery("SELECT {fn UCASE(name)}, {fn LENGTH(name)} FROM item WHERE code = 'B2'")) {
                rs.next();
                System.out.println("  {fn UCASE} = " + rs.getString(1) + ", {fn LENGTH} = " + rs.getInt(2));
            }
            // LIKE escape: find codes with a literal underscore ( _ normally matches any char)
            try (ResultSet rs = st.executeQuery("SELECT code FROM item WHERE code LIKE '%!_%' {escape '!'}")) {
                while (rs.next()) {
                    System.out.println("  code containing '_': " + rs.getString(1));
                }
            }
            // Timestamp escape {ts ...}
            try (ResultSet rs = st.executeQuery("SELECT {ts '2024-12-31 23:59:59'}")) {
                rs.next();
                System.out.println("  {ts} literal = " + rs.getTimestamp(1));
            }
        }
    }
}
