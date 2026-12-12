<%-- Course: CSC409 Advanced Java Programming
     Unit 7: Servlets and JSP - the view that java/aj_servlet_forward_include.java forwards to
     Reads the request attributes set by the servlet with request.getAttribute() and with EL.
     Deploy: copy to <tomcat>/webapps/csc409/ (Tomcat 9; works unchanged on Tomcat 10+)
     Open through the servlet: http://localhost:8080/csc409/marks?marks=72,85,91
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<div style="border:1px solid #888; padding:8px">
  <h3>Result (rendered by the JSP view)</h3>
  <p>Marks: <%= request.getAttribute("marks") %></p>
  <p>Average: ${average}</p>
  <p>Grade: ${grade}</p>
  <p>Dispatcher type: <%= request.getDispatcherType() %></p>
</div>
