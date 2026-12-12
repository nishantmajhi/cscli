/* Course: CSC409 Advanced Java Programming
 * Unit 4: JDBC - Prepared Statements
 * Parameterised INSERT/SELECT/UPDATE with ? placeholders, batch updates, generated keys,
 * and why string concatenation allows SQL injection while PreparedStatement does not.
 * Run: java -cp h2-2.2.224.jar aj_jdbc_prepared_statement.java
 * (MySQL: change URL/USER/PASSWORD and use mysql-connector-j-8.4.0.jar instead)
 */
import java.sql.*;

class aj_jdbc_prepared_statement {
    static final String URL = "jdbc:h2:mem:shop;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/shop"
    static final String USER = "sa";
    static final String PASSWORD = "";

    public static void main(String[] args) throws SQLException {
        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD)) {
            try (Statement st = con.createStatement()) {
                st.executeUpdate("CREATE TABLE users (id INT AUTO_INCREMENT PRIMARY KEY, "
                        + "username VARCHAR(30) UNIQUE, password VARCHAR(30), balance INT)");
            }

            // Batch insert with one precompiled statement; ask for the generated keys
            String insert = "INSERT INTO users (username, password, balance) VALUES (?, ?, ?)";
            try (PreparedStatement ps = con.prepareStatement(insert, Statement.RETURN_GENERATED_KEYS)) {
                Object[][] rows = {{"ram", "ram@123", 5000}, {"sita", "s1ta", 7000}, {"hari", "hari99", 3000}};
                for (Object[] r : rows) {
                    ps.setString(1, (String) r[0]);      // parameters are numbered from 1
                    ps.setString(2, (String) r[1]);
                    ps.setInt(3, (Integer) r[2]);
                    ps.addBatch();
                }
                int[] counts = ps.executeBatch();
                System.out.println("Batch inserted " + counts.length + " rows");
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    System.out.print("Generated ids:");
                    while (keys.next()) {
                        System.out.print(" " + keys.getInt(1));
                    }
                    System.out.println();
                }
            }

            // Parameterised update
            try (PreparedStatement ps = con.prepareStatement("UPDATE users SET balance = balance + ? WHERE username = ?")) {
                ps.setInt(1, 1500);
                ps.setString(2, "hari");
                System.out.println("Deposit to hari, rows updated: " + ps.executeUpdate());
            }

            // Parameterised query
            try (PreparedStatement ps = con.prepareStatement("SELECT username, balance FROM users WHERE balance >= ? ORDER BY balance DESC")) {
                ps.setInt(1, 4000);
                try (ResultSet rs = ps.executeQuery()) {
                    System.out.println("Users with balance >= 4000:");
                    while (rs.next()) {
                        System.out.println("  " + rs.getString("username") + " " + rs.getInt("balance"));
                    }
                }
            }

            // SQL injection: the attacker types a password that changes the query
            String user = "ram";
            String typed = "' OR '1'='1";
            String unsafe = "SELECT COUNT(*) FROM users WHERE username = '" + user + "' AND password = '" + typed + "'";
            try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery(unsafe)) {
                rs.next();
                System.out.println("Statement + concatenation: " + rs.getInt(1) + " match(es) -> login "
                        + (rs.getInt(1) > 0 ? "ACCEPTED (injection worked!)" : "rejected"));
            }
            try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM users WHERE username = ? AND password = ?")) {
                ps.setString(1, user);
                ps.setString(2, typed);                 // treated purely as data
                try (ResultSet rs = ps.executeQuery()) {
                    rs.next();
                    System.out.println("PreparedStatement      : " + rs.getInt(1) + " match(es) -> login "
                            + (rs.getInt(1) > 0 ? "accepted" : "REJECTED (safe)"));
                }
            }
        }
    }
}
