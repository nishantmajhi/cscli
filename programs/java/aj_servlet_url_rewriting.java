/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlets - session tracking without cookies: URL rewriting and hidden form fields
 * A three-step quiz: the answers so far travel in hidden <input> fields, and links are
 * passed through response.encodeURL() so the session id is added to the URL
 * (;jsessionid=...) when the browser does not accept cookies.
 * Needs Tomcat 9 or earlier (javax.servlet); for Tomcat 10+ change the imports to jakarta.servlet.
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_url_rewriting.java
 * Open: http://localhost:8080/csc409/quiz
 */
import java.io.IOException;
import java.io.PrintWriter;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/quiz")
public class aj_servlet_url_rewriting extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String[][] QUESTIONS = {
        {"Which keyword creates a subclass?", "extends"},
        {"Default port of the RMI registry?", "1099"},
        {"Method called once when a servlet is loaded?", "init"}};

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        Integer visits = (Integer) session.getAttribute("visits");
        session.setAttribute("visits", visits == null ? 1 : visits + 1);

        int step = 0;
        int score = 0;
        try {
            step = Integer.parseInt(req.getParameter("step"));      // from the hidden fields
            score = Integer.parseInt(req.getParameter("score"));
        } catch (NumberFormatException | NullPointerException e) {
            // first visit: start at question 0
        }
        String answer = req.getParameter("answer");
        if (answer != null && step > 0 && answer.trim().equalsIgnoreCase(QUESTIONS[step - 1][1])) {
            score++;
        }

        resp.setContentType("text/html;charset=UTF-8");
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><body>");
        if (step < QUESTIONS.length) {
            // encodeURL adds ;jsessionid=... only if the session is not tracked by a cookie
            out.println("<form method='get' action='" + resp.encodeURL("quiz") + "'>");
            out.println("<p>Question " + (step + 1) + ": " + QUESTIONS[step][0] + "</p>");
            out.println("<input name='answer'>");
            out.println("<input type='hidden' name='step' value='" + (step + 1) + "'>");   // hidden form fields
            out.println("<input type='hidden' name='score' value='" + score + "'>");
            out.println("<input type='submit' value='Next'></form>");
        } else {
            out.println("<h2>Score: " + score + " / " + QUESTIONS.length + "</h2>");
            out.println("<a href='" + resp.encodeURL("quiz") + "'>Try again</a>");
        }
        out.println("<p>Pages seen in this session: " + session.getAttribute("visits")
                + "<br>Session id from cookie: " + req.isRequestedSessionIdFromCookie()
                + ", from URL: " + req.isRequestedSessionIdFromURL() + "</p></body></html>");
    }
}
