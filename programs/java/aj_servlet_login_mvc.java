/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlet vs JSP - the MVC pattern: servlet = controller, JSP = view, bean = model
 * POST /login checks the user name and password, stores a User object in the session
 * and forwards to jsp/aj_servlet_login_mvc.jsp; GET shows the same JSP (login form or
 * welcome page); /login?logout=1 ends the session. Demo users: admin/admin123, ram/ram@123.
 * Needs Tomcat 9 or earlier (javax.servlet); for Tomcat 10+ change the imports to jakarta.servlet.
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_login_mvc.java
 * Deploy the JSP to <tomcat>/webapps/csc409/; open http://localhost:8080/csc409/login
 */
import java.io.IOException;
import java.io.Serializable;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/login")
public class aj_servlet_login_mvc extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Model: a JavaBean (public getters, Serializable so the session can be saved)
    public static class User implements Serializable {
        private static final long serialVersionUID = 1L;
        private final String username;
        private final String role;

        public User(String username, String role) {
            this.username = username;
            this.role = role;
        }

        public String getUsername() { return username; }
        public String getRole() { return role; }
    }

    // A real application would check a database table with hashed passwords
    private static final Map<String, String[]> USERS = new HashMap<>();
    static {
        USERS.put("admin", new String[] {"admin123", "Administrator"});
        USERS.put("ram", new String[] {"ram@123", "Student"});
    }

    private static final String VIEW = "/aj_servlet_login_mvc.jsp";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (req.getParameter("logout") != null) {
            HttpSession s = req.getSession(false);              // do not create one just to end it
            if (s != null) {
                s.invalidate();
            }
            req.setAttribute("message", "You have logged out.");
        }
        req.getRequestDispatcher(VIEW).forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String[] account = username == null ? null : USERS.get(username);
        if (account != null && account[0].equals(password)) {
            HttpSession session = req.getSession();
            session.setAttribute("user", new User(username, account[1]));
        } else {
            req.setAttribute("message", "Invalid user name or password.");
        }
        req.getRequestDispatcher(VIEW).forward(req, resp);
    }
}
