<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP error handling - the error page used by aj_jsp_error_page.jsp
     isErrorPage="true" makes the implicit object "exception" available.
     Deploy: copy to <tomcat>/webapps/csc409/ together with aj_jsp_error_page.jsp
--%>
<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html>
<body>
<h2 style="color:red">Sorry, something went wrong</h2>
<p>Exception: <%= exception.getClass().getName() %></p>
<p>Message: <%= exception.getMessage() %></p>
<p>Failed page: ${pageContext.errorData.requestURI}, status ${pageContext.errorData.statusCode}</p>
<a href="aj_jsp_error_page.jsp">Try again</a>
</body>
</html>
