/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlets - handling cookies (session tracking on the client side)
 * Remembers the user's name and a visit counter in cookies: request.getCookies() reads
 * them, response.addCookie() creates or updates them, setMaxAge(0) deletes them.
 * Needs Tomcat 9 or earlier (javax.servlet); for Tomcat 10+ change the imports to jakarta.servlet.
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_cookies.java
 * Open: http://localhost:8080/csc409/cookies   (then ?name=Sita, and ?logout=1)
 */
import java.io.IOException;
import java.io.PrintWriter;
import java.net.URLDecoder;
import java.net.URLEncoder;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/cookies")
public class aj_servlet_cookies extends HttpServlet {
    private static final long serialVersionUID = 1L;

    static String cookieValue(HttpServletRequest req, String name) {
        Cookie[] cookies = req.getCookies();                 // null when the browser sent none
        if (cookies != null) {
            for (Cookie c : cookies) {
                if (c.getName().equals(name)) {
                    return c.getValue();
                }
            }
        }
        return null;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("text/html;charset=UTF-8");
        if (req.getParameter("logout") != null) {
            for (String n : new String[] {"user", "visits"}) {
                Cookie c = new Cookie(n, "");
                c.setMaxAge(0);                                  // 0 = delete now
                resp.addCookie(c);
            }
            resp.getWriter().println("<p>Cookies deleted. <a href='cookies'>Start again</a></p>");
            return;
        }

        String name = req.getParameter("name");
        boolean fromCookie = false;
        if (name != null && !name.trim().isEmpty()) {
            Cookie user = new Cookie("user", URLEncoder.encode(name.trim(), "UTF-8"));   // no spaces allowed raw
            user.setMaxAge(7 * 24 * 60 * 60);                    // keep for a week (seconds)
            user.setHttpOnly(true);                              // not readable by JavaScript
            resp.addCookie(user);
        } else {
            String saved = cookieValue(req, "user");
            name = saved == null ? null : URLDecoder.decode(saved, "UTF-8");
            fromCookie = name != null;
        }

        String v = cookieValue(req, "visits");
        int visits = v == null ? 1 : Integer.parseInt(v) + 1;
        Cookie visitsCookie = new Cookie("visits", String.valueOf(visits));
        visitsCookie.setMaxAge(365 * 24 * 60 * 60);
        resp.addCookie(visitsCookie);

        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><body>");
        if (name == null) {
            out.println("<form>Your name: <input name='name'><input type='submit' value='Remember me'></form>");
        } else {
            String safe = name.replace("&", "&amp;").replace("<", "&lt;");
            out.println(fromCookie ? "<h2>Welcome back, " + safe + "! (name read from a cookie)</h2>"
                                   : "<h2>Hello, " + safe + "! Your name is now saved in a cookie.</h2>");
        }
        out.println("<p>You have visited this page " + visits + " time(s).</p>");
        out.println("<p><a href='cookies'>Reload</a> | <a href='cookies?logout=1'>Delete cookies</a></p></body></html>");
    }
}
