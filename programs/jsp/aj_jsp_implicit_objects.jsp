<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP Implicit Objects - request, response, out, session, application,
     config, pageContext, page (and exception in error pages; see aj_jsp_error_handler.jsp).
     They are available in scriptlets and expressions without being declared.
     Deploy: copy to <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/aj_jsp_implicit_objects.jsp?city=Pokhara
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    response.setHeader("X-Demo", "implicit-objects");               // response
    Integer count = (Integer) application.getAttribute("totalHits");  // application = ServletContext
    application.setAttribute("totalHits", count == null ? 1 : count + 1);
    session.setAttribute("lastPage", request.getRequestURI());        // session = HttpSession
%>
<!DOCTYPE html>
<html>
<body>
<h2>JSP implicit objects</h2>
<table border="1">
  <tr><th>Object</th><th>Type</th><th>Example</th></tr>
  <tr><td>request</td><td>HttpServletRequest</td>
      <td>method = <%= request.getMethod() %>, city parameter = <%= request.getParameter("city") %></td></tr>
  <tr><td>response</td><td>HttpServletResponse</td><td>content type = <%= response.getContentType() %></td></tr>
  <tr><td>out</td><td>JspWriter</td><td>buffer size = <%= out.getBufferSize() %> bytes; <% out.print("printed with out.print()"); %></td></tr>
  <tr><td>session</td><td>HttpSession</td><td>id = <%= session.getId() %>, new = <%= session.isNew() %></td></tr>
  <tr><td>application</td><td>ServletContext</td><td>server = <%= application.getServerInfo() %>, total hits = <%= application.getAttribute("totalHits") %></td></tr>
  <tr><td>config</td><td>ServletConfig</td><td>servlet name = <%= config.getServletName() %></td></tr>
  <tr><td>pageContext</td><td>PageContext</td><td>session attribute via pageContext = <%= pageContext.getAttribute("lastPage", PageContext.SESSION_SCOPE) %></td></tr>
  <tr><td>page</td><td>Object (this)</td><td>generated class = <%= page.getClass().getName() %></td></tr>
</table>
</body>
</html>
