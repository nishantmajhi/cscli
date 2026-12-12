/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlets - handling sessions with HttpSession (a shopping cart)
 * request.getSession() finds or creates the session (its id travels in the JSESSIONID
 * cookie); attributes stored in it survive between requests of the same user.
 * Needs Tomcat 9 or earlier (javax.servlet); for Tomcat 10+ change the imports to jakarta.servlet.
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_http_session.java
 * Open: http://localhost:8080/csc409/cart
 */
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.Map;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/cart")
public class aj_servlet_http_session extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String[] PRODUCTS = {"Pen", "Notebook", "Calculator", "USB Drive"};

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();                // create if it does not exist
        if (req.getParameter("clear") != null) {
            session.invalidate();                               // end the session (logout)
            resp.sendRedirect("cart");
            return;
        }
        session.setMaxInactiveInterval(15 * 60);                // expire after 15 idle minutes

        @SuppressWarnings("unchecked")
        Map<String, Integer> cart = (Map<String, Integer>) session.getAttribute("cart");
        if (cart == null) {
            cart = new LinkedHashMap<>();
            session.setAttribute("cart", cart);
        }
        String add = req.getParameter("add");
        if (add != null) {
            for (String p : PRODUCTS) {                          // accept only known products
                if (p.equals(add)) {
                    cart.merge(p, 1, Integer::sum);
                }
            }
        }

        resp.setContentType("text/html;charset=UTF-8");
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html><html><body><h2>Shop</h2>");
        for (String p : PRODUCTS) {
            out.println("<a href='cart?add=" + p.replace(" ", "+") + "'>Add " + p + "</a><br>");
        }
        out.println("<h3>Your cart</h3>");
        if (cart.isEmpty()) {
            out.println("<p>(empty)</p>");
        } else {
            out.println("<ul>");
            for (Map.Entry<String, Integer> e : cart.entrySet()) {
                out.println("<li>" + e.getKey() + " x " + e.getValue() + "</li>");
            }
            out.println("</ul>");
        }
        out.println("<p>Session id: " + session.getId() + "<br>New session: " + session.isNew()
                + "<br>Created: " + new Date(session.getCreationTime())
                + "<br>Last accessed: " + new Date(session.getLastAccessedTime()) + "</p>");
        out.println("<a href='cart?clear=1'>Empty cart (invalidate session)</a></body></html>");
    }
}
