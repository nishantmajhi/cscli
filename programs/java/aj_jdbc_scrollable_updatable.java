/* Course: CSC409 Advanced Java Programming
 * Unit 4: JDBC - Scrollable and Updatable Result Sets
 * TYPE_SCROLL_INSENSITIVE lets the cursor move anywhere (first, last, absolute, relative,
 * previous); CONCUR_UPDATABLE lets you change, insert and delete rows through the ResultSet.
 * Run: java -cp h2-2.2.224.jar aj_jdbc_scrollable_updatable.java
 * (MySQL: change URL/USER/PASSWORD and use mysql-connector-j-8.4.0.jar instead)
 */
import java.sql.*;

class aj_jdbc_scrollable_updatable {
    static final String URL = "jdbc:h2:mem:library;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/library"
    static final String USER = "sa";
    static final String PASSWORD = "";

    static void printRow(String label, ResultSet rs) throws SQLException {
        System.out.printf("%-22s row %d: %s (%s) Rs %d%n", label, rs.getRow(),
                rs.getString("title"), rs.getString("author"), rs.getInt("price"));
    }

    public static void main(String[] args) throws SQLException {
        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD)) {
            try (Statement st = con.createStatement()) {
                st.executeUpdate("CREATE TABLE book (id INT PRIMARY KEY, title VARCHAR(50), author VARCHAR(40), price INT)");
                st.executeUpdate("INSERT INTO book VALUES (1, 'Core Java I', 'Horstmann', 1800), "
                        + "(2, 'Core Java II', 'Horstmann', 2000), (3, 'Complete Reference', 'Schildt', 1500), "
                        + "(4, 'Black Book', 'DT Editorial', 900), (5, 'Head First Java', 'Sierra', 1200)");
            }
            DatabaseMetaData md = con.getMetaData();
            System.out.println("Supports scroll-insensitive + updatable: "
                    + md.supportsResultSetConcurrency(ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_UPDATABLE));

            try (Statement st = con.createStatement(ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_UPDATABLE);
                 ResultSet rs = st.executeQuery("SELECT id, title, author, price FROM book ORDER BY id")) {
                // Scrolling
                rs.last();
                printRow("last()", rs);
                System.out.println("Number of rows = " + rs.getRow());
                rs.first();
                printRow("first()", rs);
                rs.absolute(3);
                printRow("absolute(3)", rs);
                rs.relative(-1);
                printRow("relative(-1)", rs);
                rs.absolute(-1);                          // negative counts from the end
                printRow("absolute(-1)", rs);
                rs.previous();
                printRow("previous()", rs);

                // Updating the current row (row 4) through the result set
                rs.updateInt("price", 950);
                rs.updateRow();
                System.out.println("Updated price of row 4 to 950");

                // Inserting a row: move to the special insert row, fill it, insert
                rs.moveToInsertRow();
                rs.updateInt("id", 6);
                rs.updateString("title", "Java Network Programming");
                rs.updateString("author", "Harold");
                rs.updateInt("price", 2500);
                rs.insertRow();
                rs.moveToCurrentRow();
                System.out.println("Inserted book 6");

                // Deleting a row
                rs.first();
                rs.deleteRow();
                System.out.println("Deleted the first row");

                // Whether this result set shows its own inserts/deletes depends on the driver
                System.out.println("Own deletes visible: " + md.ownDeletesAreVisible(ResultSet.TYPE_SCROLL_INSENSITIVE)
                        + ", own inserts visible: " + md.ownInsertsAreVisible(ResultSet.TYPE_SCROLL_INSENSITIVE));
                System.out.println("Iterating backwards from afterLast() (a snapshot of the query):");
                rs.afterLast();
                while (rs.previous()) {
                    System.out.println("  " + rs.getInt("id") + " " + rs.getString("title"));
                }
            }

            System.out.println("Table contents now:");
            try (Statement st = con.createStatement(); ResultSet rs = st.executeQuery("SELECT * FROM book ORDER BY id")) {
                while (rs.next()) {
                    System.out.println("  " + rs.getInt("id") + " " + rs.getString("title") + " Rs " + rs.getInt("price"));
                }
            }
        }
    }
}
