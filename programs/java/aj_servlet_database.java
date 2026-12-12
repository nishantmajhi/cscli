/* Course: CSC409 Advanced Java Programming
 * Unit 7: Database access with servlets - a guest book
 * init() opens the database and creates the table; doGet() lists entries from a SELECT;
 * doPost() inserts a new entry with a PreparedStatement, then redirects (Post/Redirect/Get).
 * Needs Tomcat 9 or earlier (javax.servlet) and a JDBC driver jar in WEB-INF/lib
 * (h2-2.2.224.jar for the URL below, or mysql-connector-j for the MySQL URL).
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_database.java
 * Open: http://localhost:8080/csc409/guestbook
 */
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(urlPatterns = "/guestbook", loadOnStartup = 1)
public class aj_servlet_database extends HttpServlet {
    private static final long serialVersionUID = 1L;
    static final String URL = "jdbc:h2:mem:guestbook;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/guestbook"
    static final String USER = "sa";
    static final String PASSWORD = "";

    @Override
    public void init() throws ServletException {
        try {
            Class.forName("org.h2.Driver");          // in a web app, load the driver explicitly
            // MySQL: Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
                 Statement st = con.createStatement()) {
                st.executeUpdate("CREATE TABLE IF NOT EXISTS guest (id INT AUTO_INCREMENT PRIMARY KEY, "
                        + "name VARCHAR(40), message VARCHAR(200), posted TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
            }
        } catch (ClassNotFoundException | SQLException e) {
            throw new ServletException("Database setup failed", e);
        }
    }

    static String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        resp.setContentType("text/html;charset=UTF-8");
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><body><h2>Guest Book</h2>");
        out.println("<form method='post'>Name: <input name='name'> Message: <input name='message' size='40'>"
                + " <input type='submit' value='Sign'></form><table border='1'><tr><th>#</th><th>Name</th><th>Message</th><th>Time</th></tr>");
        try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT id, name, message, posted FROM guest ORDER BY id DESC")) {
            while (rs.next()) {
                out.println("<tr><td>" + rs.getInt("id") + "</td><td>" + esc(rs.getString("name")) + "</td><td>"
                        + esc(rs.getString("message")) + "</td><td>" + rs.getTimestamp("posted") + "</td></tr>");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        out.println("</table></body></html>");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        req.setCharacterEncoding("UTF-8");
        String name = req.getParameter("name");
        String message = req.getParameter("message");
        if (name != null && !name.trim().isEmpty() && message != null && !message.trim().isEmpty()) {
            try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
                 PreparedStatement ps = con.prepareStatement("INSERT INTO guest (name, message) VALUES (?, ?)")) {
                ps.setString(1, name.trim());
                ps.setString(2, message.trim());
                ps.executeUpdate();
            } catch (SQLException e) {
                throw new ServletException(e);
            }
        }
        resp.sendRedirect("guestbook");             // reloading the page will not post twice
    }
}
