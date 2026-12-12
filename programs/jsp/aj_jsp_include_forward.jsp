<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP include directive vs jsp:include and jsp:forward actions (with jsp:param)
     <%@ include %> copies the file's text in at translation time; <jsp:include> calls
     the page at request time and inserts its output; <jsp:forward> hands the request over.
     Deploy: copy this and aj_jsp_footer.jsp to <tomcat>/webapps/csc409/ and open
     http://localhost:8080/csc409/aj_jsp_include_forward.jsp  (add ?go=footer to forward)
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<% if ("footer".equals(request.getParameter("go"))) { %>
  <jsp:forward page="aj_jsp_footer.jsp">
    <jsp:param name="note" value="reached by jsp:forward" />
  </jsp:forward>
<% } %>
<!DOCTYPE html>
<html>
<body>
<h2>Include and forward</h2>
<p>1. Dynamic include (jsp:include, runs the footer page now, passing a parameter):</p>
<jsp:include page="aj_jsp_footer.jsp">
  <jsp:param name="note" value="included at request time" />
</jsp:include>
<p>2. Static include (include directive, the footer's text becomes part of this page):</p>
<%@ include file="aj_jsp_footer.jsp" %>
<p><a href="?go=footer">Forward to the footer page</a></p>
</body>
</html>
