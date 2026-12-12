/* Course: CSC409 Advanced Java Programming
 * Unit 4: JDBC - managing connections, Statement, DDL and DML operations, ResultSet,
 * ResultSetMetaData and SQLException (message, SQLState, error code).
 * Needs a JDBC driver jar. Run with H2 (in-memory, no server needed, Java 11+):
 *   java -cp h2-2.2.224.jar aj_jdbc_connect_crud.java
 * For MySQL use the URL in the comment and: java -cp mysql-connector-j-8.4.0.jar aj_jdbc_connect_crud.java
 */
import java.sql.*;

class aj_jdbc_connect_crud {
    // JDBC URL: jdbc:<subprotocol>:<database details>
    static final String URL = "jdbc:h2:mem:college;DB_CLOSE_DELAY=-1";
    // MySQL (Type 4 driver, Connector/J): "jdbc:mysql://localhost:3306/college"
    static final String USER = "sa";        // MySQL: "root"
    static final String PASSWORD = "";      // MySQL: your password

    public static void main(String[] args) {
        // JDBC 4+ drivers register themselves (no Class.forName needed). Driver types:
        // 1 JDBC-ODBC bridge, 2 native API, 3 network protocol (middleware), 4 pure Java (thin).
        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
             Statement st = con.createStatement()) {
            DatabaseMetaData md = con.getMetaData();
            System.out.println("Connected to " + md.getDatabaseProductName() + " "
                    + md.getDatabaseProductVersion() + " using " + md.getDriverName());

            // DDL: executeUpdate returns 0 for DDL
            st.executeUpdate("DROP TABLE IF EXISTS student");
            st.executeUpdate("CREATE TABLE student (roll INT PRIMARY KEY, name VARCHAR(40) NOT NULL, "
                    + "marks DECIMAL(5,2), city VARCHAR(30))");
            System.out.println("Table created");

            // DML: executeUpdate returns the number of affected rows
            int n = st.executeUpdate("INSERT INTO student VALUES "
                    + "(1, 'Asha', 78.5, 'Kathmandu'), (2, 'Bikash', 65, 'Pokhara'), "
                    + "(3, 'Chandra', 91, 'Lalitpur'), (4, 'Dipa', 84.25, 'Kathmandu')");
            System.out.println("Inserted " + n + " rows");
            n = st.executeUpdate("UPDATE student SET marks = marks + 5 WHERE city = 'Kathmandu'");
            System.out.println("Updated " + n + " rows (+5 marks for Kathmandu)");
            n = st.executeUpdate("DELETE FROM student WHERE roll = 2");
            System.out.println("Deleted " + n + " row");

            // Query: executeQuery returns a ResultSet; next() moves the cursor
            try (ResultSet rs = st.executeQuery("SELECT roll, name, marks, city FROM student ORDER BY roll")) {
                ResultSetMetaData meta = rs.getMetaData();
                for (int i = 1; i <= meta.getColumnCount(); i++) {     // columns count from 1
                    System.out.println("column " + i + ": " + meta.getColumnName(i) + " " + meta.getColumnTypeName(i));
                }
                System.out.printf("%-12s%-12s%-12s%-12s%n", "ROLL", "NAME", "MARKS", "CITY");
                while (rs.next()) {
                    System.out.printf("%-12d%-12s%-12.2f%-12s%n", rs.getInt("roll"), rs.getString("name"),
                            rs.getDouble(3), rs.getString(4));
                }
            }

            try (ResultSet rs = st.executeQuery("SELECT COUNT(*), AVG(marks) FROM student")) {
                rs.next();
                System.out.printf("Students: %d, average marks: %.2f%n", rs.getInt(1), rs.getDouble(2));
            }

            // A deliberate error to show SQLException details
            st.executeUpdate("INSERT INTO student VALUES (1, 'Duplicate', 50, 'Bhaktapur')");
        } catch (SQLException e) {
            System.out.println("SQLException caught:");
            System.out.println("  message    : " + e.getMessage().split("\n")[0]);
            System.out.println("  SQLState   : " + e.getSQLState());   // 23505 = unique violation
            System.out.println("  error code : " + e.getErrorCode());
        }
    }
}
