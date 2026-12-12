/* Course: CSC409 Advanced Java Programming
 * Unit 4: JDBC - Transactions
 * setAutoCommit(false), commit(), rollback() and savepoints: a fund transfer that must
 * either fully happen or not happen at all, plus the isolation level of the connection.
 * Run: java -cp h2-2.2.224.jar aj_jdbc_transactions.java
 * (MySQL InnoDB: change URL/USER/PASSWORD and use mysql-connector-j-8.4.0.jar instead)
 */
import java.sql.*;

class aj_jdbc_transactions {
    static final String URL = "jdbc:h2:mem:bank;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/bank"  (tables must use the InnoDB engine)
    static final String USER = "sa";
    static final String PASSWORD = "";

    static void transfer(Connection con, String from, String to, int amount) throws SQLException {
        con.setAutoCommit(false);                       // start a transaction
        try (PreparedStatement debit = con.prepareStatement("UPDATE account SET balance = balance - ? WHERE name = ?");
             PreparedStatement credit = con.prepareStatement("UPDATE account SET balance = balance + ? WHERE name = ?");
             PreparedStatement check = con.prepareStatement("SELECT balance FROM account WHERE name = ?")) {
            debit.setInt(1, amount);
            debit.setString(2, from);
            debit.executeUpdate();
            check.setString(1, from);
            try (ResultSet rs = check.executeQuery()) {
                rs.next();
                if (rs.getInt(1) < 0) {
                    throw new SQLException("Insufficient balance in " + from + "'s account");
                }
            }
            credit.setInt(1, amount);
            credit.setString(2, to);
            if (credit.executeUpdate() != 1) {
                throw new SQLException("No account named " + to);
            }
            con.commit();                               // make both updates permanent
            System.out.println("Transfer " + from + " -> " + to + " of " + amount + ": COMMITTED");
        } catch (SQLException e) {
            con.rollback();                             // undo the debit
            System.out.println("Transfer " + from + " -> " + to + " of " + amount + ": ROLLED BACK (" + e.getMessage() + ")");
        } finally {
            con.setAutoCommit(true);
        }
    }

    static void show(Connection con) throws SQLException {
        try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery("SELECT name, balance FROM account ORDER BY name")) {
            StringBuilder sb = new StringBuilder("  balances:");
            while (rs.next()) {
                sb.append(' ').append(rs.getString(1)).append('=').append(rs.getInt(2));
            }
            System.out.println(sb);
        }
    }

    public static void main(String[] args) throws SQLException {
        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD)) {
            try (Statement st = con.createStatement()) {
                st.executeUpdate("CREATE TABLE account (name VARCHAR(20) PRIMARY KEY, balance INT)");
                st.executeUpdate("INSERT INTO account VALUES ('Ram', 1000), ('Sita', 500)");
            }
            System.out.println("Isolation level: " + con.getTransactionIsolation()
                    + " (" + Connection.TRANSACTION_READ_COMMITTED + " = READ_COMMITTED)");
            show(con);
            transfer(con, "Ram", "Sita", 300);
            show(con);
            transfer(con, "Sita", "Ram", 5000);          // fails: insufficient balance
            show(con);
            transfer(con, "Ram", "Gita", 100);           // fails: no such account
            show(con);

            // Savepoints: roll back part of a transaction
            con.setAutoCommit(false);
            try (Statement st = con.createStatement()) {
                st.executeUpdate("INSERT INTO account VALUES ('Hari', 200)");
                Savepoint sp = con.setSavepoint("afterHari");
                st.executeUpdate("INSERT INTO account VALUES ('Gita', 900)");
                con.rollback(sp);                          // undo only the Gita insert
                con.commit();
            }
            con.setAutoCommit(true);
            System.out.println("After savepoint demo (Hari kept, Gita rolled back):");
            show(con);
        }
    }
}
