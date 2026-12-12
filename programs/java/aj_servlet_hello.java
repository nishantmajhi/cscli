/* Course: CSC409 Advanced Java Programming
 * Unit 7: Servlets - life cycle (init, service/doGet, destroy) and writing a servlet.
 * The container creates ONE instance, calls init() once, calls service() -> doGet() for
 * every request (each on its own thread) and destroy() at shutdown.
 * Needs a servlet container with javax.servlet: Tomcat 9 or earlier (Tomcat 10+: use jakarta.servlet.*).
 * Build: javac -cp <tomcat>/lib/servlet-api.jar -d <tomcat>/webapps/csc409/WEB-INF/classes aj_servlet_hello.java
 * Open: http://localhost:8080/csc409/hello
 */
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;
import java.util.concurrent.atomic.AtomicInteger;
import javax.servlet.ServletConfig;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/* The annotation replaces this web.xml mapping (Servlet 3.0+):
 *   <servlet><servlet-name>hello</servlet-name><servlet-class>aj_servlet_hello</servlet-class>
 *            <init-param><param-name>greeting</param-name><param-value>Namaste</param-value></init-param></servlet>
 *   <servlet-mapping><servlet-name>hello</servlet-name><url-pattern>/hello</url-pattern></servlet-mapping>
 */
@WebServlet(urlPatterns = "/hello", loadOnStartup = 1,
        initParams = @javax.servlet.annotation.WebInitParam(name = "greeting", value = "Namaste"))
public class aj_servlet_hello extends HttpServlet {      // public: the container instantiates it
    private static final long serialVersionUID = 1L;
    private final AtomicInteger requests = new AtomicInteger();   // shared by all request threads
    private String greeting;
    private LocalDateTime loadedAt;

    @Override
    public void init(ServletConfig config) throws ServletException {
        super.init(config);                              // keep the config for getServletConfig()
        greeting = config.getInitParameter("greeting");
        loadedAt = LocalDateTime.now();
        log("init(): servlet loaded, greeting = " + greeting);   // goes to the container log
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html;charset=UTF-8");
        int n = requests.incrementAndGet();
        try (PrintWriter out = response.getWriter()) {
            out.println("<!DOCTYPE html><html><head><title>Hello Servlet</title></head><body>");
            out.println("<h1>" + greeting + " from a servlet!</h1>");
            out.println("<p>Loaded at " + loadedAt + "; this is request number " + n + ".</p>");
            out.println("<p>Served by thread " + Thread.currentThread().getName() + "</p>");
            out.println("<p>Servlet name: " + getServletName() + ", container: "
                    + getServletContext().getServerInfo() + "</p>");
            out.println("</body></html>");
        }
    }

    @Override
    public void destroy() {
        log("destroy(): servlet unloaded after " + requests.get() + " requests");
    }
}
