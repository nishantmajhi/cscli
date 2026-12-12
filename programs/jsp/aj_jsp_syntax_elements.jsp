<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP Syntax - directives, declarations, expressions, scriptlets and comments
     A multiplication table and a hit counter. JSP comments like this one are not sent
     to the browser; HTML comments are. The JSP is translated into a servlet on first use.
     Deploy: copy to <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/aj_jsp_syntax_elements.jsp?n=7
--%>
<%-- Directive: settings for the generated servlet (imports, content type, ...) --%>
<%@ page contentType="text/html;charset=UTF-8" import="java.time.LocalDate, java.time.format.DateTimeFormatter" %>
<%!
    // Declaration: becomes a field / method of the generated servlet class (shared by all requests)
    private int hits = 0;

    private synchronized int nextHit() {
        return ++hits;
    }

    private String square(int x) {
        return x + "&sup2; = " + (x * x);
    }
%>
<!DOCTYPE html>
<html>
<head><title>JSP Syntax Elements</title></head>
<body>
<!-- An HTML comment: visible with "view source" in the browser -->
<h2>JSP syntax elements</h2>
<p>Today is <%= LocalDate.now().format(DateTimeFormatter.ofPattern("dd MMM yyyy")) %>
   and this page has been viewed <%= nextHit() %> time(s).</p>
<p>Expression calling a declared method: <%= square(12) %></p>
<%
    // Scriptlet: Java code that runs on every request, inside _jspService()
    int n = 5;
    String p = request.getParameter("n");
    if (p != null && p.matches("\\d{1,2}")) {
        n = Integer.parseInt(p);
    }
%>
<h3>Multiplication table of <%= n %></h3>
<table border="1">
<% for (int i = 1; i <= 10; i++) { %>
  <tr><td><%= n %> x <%= i %></td><td><%= n * i %></td></tr>
<% } %>
</table>
<p>Try <a href="?n=9">?n=9</a></p>
</body>
</html>
