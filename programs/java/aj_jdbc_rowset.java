/* Course: CSC409 Advanced Java Programming
 * Unit 4: JDBC - Row Sets and Cached Row Sets (javax.sql.rowset)
 * JdbcRowSet: a connected, scrollable, JavaBean-style wrapper around a ResultSet.
 * CachedRowSet: a disconnected row set - fill it, close the connection, edit offline,
 * then acceptChanges() writes the changes back.
 * Run: java -cp h2-2.2.224.jar aj_jdbc_rowset.java
 * (MySQL: change URL/USER/PASSWORD and use mysql-connector-j-8.4.0.jar instead)
 */
import java.sql.*;
import javax.sql.rowset.CachedRowSet;
import javax.sql.rowset.JdbcRowSet;
import javax.sql.rowset.RowSetFactory;
import javax.sql.rowset.RowSetProvider;

class aj_jdbc_rowset {
    static final String URL = "jdbc:h2:mem:hr;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/hr"
    static final String USER = "sa";
    static final String PASSWORD = "";

    public static void main(String[] args) throws SQLException {
        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
             Statement st = con.createStatement()) {
            st.executeUpdate("CREATE TABLE emp (id INT PRIMARY KEY, name VARCHAR(30), salary INT)");
            st.executeUpdate("INSERT INTO emp VALUES (1, 'Anil', 40000), (2, 'Binita', 52000), (3, 'Chetan', 47000)");
        }
        RowSetFactory factory = RowSetProvider.newFactory();

        // 1. JdbcRowSet: set properties like a bean, then execute(); it keeps the connection
        try (JdbcRowSet jrs = factory.createJdbcRowSet()) {
            jrs.setUrl(URL);
            jrs.setUsername(USER);
            jrs.setPassword(PASSWORD);
            jrs.setCommand("SELECT id, name, salary FROM emp WHERE salary > ?");
            jrs.setInt(1, 45000);
            jrs.execute();
            System.out.println("JdbcRowSet (salary > 45000), read backwards:");
            jrs.afterLast();
            while (jrs.previous()) {                      // row sets are scrollable by default
                System.out.println("  " + jrs.getInt("id") + " " + jrs.getString("name") + " " + jrs.getInt("salary"));
            }
        }

        // 2. CachedRowSet: works while disconnected
        try (CachedRowSet crs = factory.createCachedRowSet()) {
            crs.setUrl(URL);
            crs.setUsername(USER);
            crs.setPassword(PASSWORD);
            crs.setCommand("SELECT id, name, salary FROM emp");
            crs.setKeyColumns(new int[] {1});             // primary key column, used when writing back
            crs.execute();                                // connects, fills, disconnects
            System.out.println("CachedRowSet loaded " + crs.size() + " rows; now editing offline");

            while (crs.next()) {                          // 10% raise for everyone
                crs.updateInt("salary", crs.getInt("salary") * 11 / 10);
                crs.updateRow();
            }
            crs.moveToInsertRow();
            crs.updateInt("id", 4);
            crs.updateString("name", "Deepa");
            crs.updateInt("salary", 60000);
            crs.insertRow();
            crs.moveToCurrentRow();

            try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD)) {
                con.setAutoCommit(false);                 // the writer commits itself
                crs.acceptChanges(con);                   // reconnect and write the changes
            }
            System.out.println("Changes accepted");
        }

        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT * FROM emp ORDER BY id")) {
            System.out.println("Table emp in the database:");
            while (rs.next()) {
                System.out.println("  " + rs.getInt(1) + " " + rs.getString(2) + " " + rs.getInt(3));
            }
        }
    }
}
