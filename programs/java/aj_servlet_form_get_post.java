/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlets - reading form parameters and processing forms; GET vs POST.
 * doGet() sends an HTML form (method="post"); doPost() reads getParameter() and
 * getParameterValues() (check boxes), validates them and shows a result page.
 * Needs Tomcat 9 or earlier (javax.servlet); for Tomcat 10+ change the imports to jakarta.servlet.
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_form_get_post.java
 * Open: http://localhost:8080/csc409/register
 */
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/register")
public class aj_servlet_form_get_post extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Escape user input before writing it into HTML (prevents cross-site scripting)
    static String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("text/html;charset=UTF-8");
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><body><h2>Student Registration</h2>");
        out.println("<form method='post' action='register'>");
        out.println("Name: <input name='name'><br>");
        out.println("Email: <input name='email' type='email'><br>");
        out.println("Semester: <select name='semester'><option>V</option><option>VII</option><option>VIII</option></select><br>");
        out.println("Gender: <input type='radio' name='gender' value='Male' checked>Male "
                + "<input type='radio' name='gender' value='Female'>Female<br>");
        out.println("Electives: <input type='checkbox' name='elective' value='Advanced Java'>Advanced Java "
                + "<input type='checkbox' name='elective' value='Distributed Networking'>Distributed Networking "
                + "<input type='checkbox' name='elective' value='Mobile App Development'>Mobile App Development<br>");
        out.println("<input type='submit' value='Register'></form>");
        out.println("<p>GET request: parameters would be in the URL, e.g. register?name=Ram</p></body></html>");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");                    // before reading any parameter
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String semester = req.getParameter("semester");
        String gender = req.getParameter("gender");
        String[] electives = req.getParameterValues("elective");   // null if none ticked

        List<String> errors = new ArrayList<>();
        if (name == null || name.trim().isEmpty()) {
            errors.add("Name is required");
        }
        if (email == null || !email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) {
            errors.add("A valid email is required");
        }

        resp.setContentType("text/html;charset=UTF-8");
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><body>");
        if (!errors.isEmpty()) {
            out.println("<h2>Please correct:</h2><ul>");
            for (String e : errors) {
                out.println("<li>" + e + "</li>");
            }
            out.println("</ul><a href='register'>Back to the form</a>");
        } else {
            out.println("<h2>Registered successfully</h2>");
            out.println("<p>Name: " + esc(name) + "<br>Email: " + esc(email) + "<br>Semester: " + esc(semester)
                    + "<br>Gender: " + esc(gender) + "</p>");
            out.println("<p>Electives: " + (electives == null ? "none" : esc(String.join(", ", electives))) + "</p>");
            out.println("<p>Request method: " + req.getMethod() + " (data sent in the request body)</p>");
        }
        out.println("</body></html>");
    }
}
