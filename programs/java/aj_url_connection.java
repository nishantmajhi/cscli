/* Course: CSC409 Advanced Java Programming
 * Unit 5: Working with URLs and the URLConnection class
 * Splits a URL into its parts, then uses URLConnection/HttpURLConnection to GET a page
 * (reading response code and headers) and to POST form data. To run without internet
 * it first starts a tiny local web server (com.sun.net.httpserver, part of the JDK).
 * Run: java aj_url_connection.java        (or give a URL to fetch: java aj_url_connection.java https://example.com)
 */
import com.sun.net.httpserver.HttpServer;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

class aj_url_connection {
    public static void main(String[] args) throws IOException {
        // 1. Parts of a URL
        // URI.create(...).toURL() replaces the URL(String) constructor, deprecated since Java 20
        URI demoUri = URI.create("https://www.tu.edu.np:443/pages/notice.php?year=2079&type=exam#latest");
        URL demo = demoUri.toURL();
        System.out.println("protocol=" + demo.getProtocol() + " host=" + demo.getHost() + " port=" + demo.getPort()
                + " defaultPort=" + demo.getDefaultPort());
        System.out.println("path=" + demo.getPath() + " query=" + demo.getQuery() + " ref=" + demo.getRef());
        System.out.println("relative URL 'syllabus.pdf' -> " + demoUri.resolve("syllabus.pdf").toURL());

        // 2. A local server so the program does not depend on the internet
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/hello", exchange -> {
            String body = "method=" + exchange.getRequestMethod();
            if ("POST".equals(exchange.getRequestMethod())) {
                body += " data=" + new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);
            }
            byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().add("Content-Type", "text/plain; charset=utf-8");
            exchange.sendResponseHeaders(200, bytes.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(bytes);
            }
        });
        server.start();
        String base = args.length > 0 ? args[0] : "http://127.0.0.1:" + server.getAddress().getPort() + "/hello";

        try {
            // 3. GET with URLConnection: connect, read headers, read the body
            URL url = URI.create(base).toURL();
            URLConnection conn = url.openConnection();
            conn.setConnectTimeout(5000);
            conn.connect();
            System.out.println("\nGET " + url);
            if (conn instanceof HttpURLConnection) {
                System.out.println("Response code: " + ((HttpURLConnection) conn).getResponseCode());
            }
            System.out.println("Content-Type: " + conn.getContentType() + ", length: " + conn.getContentLength());
            for (Map.Entry<String, List<String>> h : conn.getHeaderFields().entrySet()) {
                System.out.println("  header " + h.getKey() + ": " + h.getValue());
            }
            try (BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                int shown = 0;
                while ((line = in.readLine()) != null && shown++ < 5) {
                    System.out.println("  body: " + line);
                }
            }

            // 4. POST form data with HttpURLConnection (only to our own local server)
            if (args.length == 0) {
                HttpURLConnection post = (HttpURLConnection) url.openConnection();
                post.setRequestMethod("POST");
                post.setDoOutput(true);                       // we will write a request body
                post.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
                String form = "name=" + URLEncoder.encode("Ram Bahadur", "UTF-8") + "&course=CSC409";
                try (OutputStream os = post.getOutputStream()) {
                    os.write(form.getBytes(StandardCharsets.UTF_8));
                }
                System.out.println("\nPOST " + url + " -> " + post.getResponseCode());
                try (InputStream in = post.getInputStream()) {
                    System.out.println("  body: " + new String(in.readAllBytes(), StandardCharsets.UTF_8));
                }
                post.disconnect();
            }
        } finally {
            server.stop(0);
        }
    }
}
