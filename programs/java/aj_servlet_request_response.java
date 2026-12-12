/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlets - handling the HTTP request and response
 * Shows request line data (method, URI, query string, protocol), client data, all
 * request headers and parameters; sets response headers and status codes, and
 * redirects with sendRedirect() (?go=hello) or sends an error with sendError() (?fail=1).
 * Needs Tomcat 9 or earlier (javax.servlet); for Tomcat 10+ change the imports to jakarta.servlet.
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_request_response.java
 * Open: http://localhost:8080/csc409/request-info?x=1&y=2
 */
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Collections;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/request-info")
public class aj_servlet_request_response extends HttpServlet {
    private static final long serialVersionUID = 1L;

    static String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if ("hello".equals(req.getParameter("go"))) {
            resp.sendRedirect(req.getContextPath() + "/hello");          // 302 + Location header
            return;
        }
        if (req.getParameter("fail") != null) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "You asked for an error");   // 403
            return;
        }

        resp.setStatus(HttpServletResponse.SC_OK);
        resp.setContentType("text/html;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-cache");                      // custom response headers
        resp.setHeader("X-Course", "CSC409");
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><body><h2>Request information</h2><table border='1'>");
        row(out, "Method", req.getMethod());
        row(out, "Request URI", req.getRequestURI());
        row(out, "Request URL", req.getRequestURL().toString());
        row(out, "Context path", req.getContextPath());
        row(out, "Servlet path", req.getServletPath());
        row(out, "Query string", req.getQueryString());
        row(out, "Protocol", req.getProtocol());
        row(out, "Client address", req.getRemoteAddr());
        row(out, "Server", req.getServerName() + ":" + req.getServerPort());
        out.println("</table><h3>Headers</h3><table border='1'>");
        for (String h : Collections.list(req.getHeaderNames())) {
            row(out, h, req.getHeader(h));
        }
        out.println("</table><h3>Parameters</h3><table border='1'>");
        for (String p : Collections.list(req.getParameterNames())) {
            row(out, p, String.join(", ", req.getParameterValues(p)));
        }
        out.println("</table><p><a href='?go=hello'>redirect</a> | <a href='?fail=1'>error 403</a></p></body></html>");
    }

    private static void row(PrintWriter out, String name, String value) {
        out.println("<tr><td>" + esc(name) + "</td><td>" + esc(value) + "</td></tr>");
    }
}
