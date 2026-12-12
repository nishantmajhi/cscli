/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlets - RequestDispatcher forward() and include(), request attributes
 * The servlet computes a result, stores it in a request attribute and forwards to the
 * JSP view jsp/aj_servlet_forward_include.jsp (same name stem). With ?mode=include it
 * writes its own output and includes the JSP's output in the middle of it instead.
 * Needs Tomcat 9 or earlier (javax.servlet); for Tomcat 10+ change the imports to jakarta.servlet.
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_forward_include.java
 * Deploy the JSP to <tomcat>/webapps/csc409/; open http://localhost:8080/csc409/marks?marks=72,85,91
 */
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Arrays;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/marks")
public class aj_servlet_forward_include extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String input = req.getParameter("marks");
        int[] marks;
        try {
            marks = Arrays.stream((input == null ? "60,70,80" : input).split(","))
                    .map(String::trim).mapToInt(Integer::parseInt).toArray();
        } catch (NumberFormatException e) {
            marks = new int[0];
        }
        double average = Arrays.stream(marks).average().orElse(0);

        // Data for the view travels as request attributes
        req.setAttribute("marks", Arrays.toString(marks));
        req.setAttribute("average", String.format("%.2f", average));
        req.setAttribute("grade", average >= 80 ? "Distinction" : average >= 60 ? "First division" : "Second division or below");

        RequestDispatcher view = req.getRequestDispatcher("/aj_servlet_forward_include.jsp");
        if ("include".equals(req.getParameter("mode"))) {
            resp.setContentType("text/html;charset=UTF-8");
            PrintWriter out = resp.getWriter();
            out.println("<html><body><p>[servlet output before the include]</p>");
            view.include(req, resp);                  // JSP output inserted here; control comes back
            out.println("<p>[servlet output after the include]</p></body></html>");
        } else {
            view.forward(req, resp);                  // the JSP produces the whole response
        }
    }
}
