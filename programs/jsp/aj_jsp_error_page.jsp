<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP page directive errorPage - a page that may throw an exception
     Divides two numbers; dividing by zero (or bad input) throws an exception, and the
     container forwards to aj_jsp_error_handler.jsp, which has isErrorPage="true".
     Deploy: copy both JSPs to <tomcat>/webapps/csc409/ and open
     http://localhost:8080/csc409/aj_jsp_error_page.jsp?a=10&b=0
--%>
<%@ page contentType="text/html;charset=UTF-8" errorPage="aj_jsp_error_handler.jsp" %>
<%
    String a = request.getParameter("a");
    String b = request.getParameter("b");
    int x = Integer.parseInt(a == null ? "10" : a);     // NumberFormatException for bad input
    int y = Integer.parseInt(b == null ? "2" : b);
    int q = x / y;                                      // ArithmeticException when y == 0
%>
<!DOCTYPE html>
<html>
<body>
<h2><%= x %> / <%= y %> = <%= q %></h2>
<p>Try <a href="?a=10&amp;b=0">b = 0</a> or <a href="?a=ten&amp;b=2">a = ten</a> to see the error page.</p>
</body>
</html>
