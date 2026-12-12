<%-- Course: CSC409 Advanced Java Programming
     Unit 7: Servlet vs JSP - the view of the MVC login example (controller: java/aj_servlet_login_mvc.java)
     Shows the login form, or a welcome page when the session holds a "user" object.
     Uses only EL and HTML (no Java code), so the view stays separate from the logic.
     Deploy: copy to <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/login
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head><title>Login (MVC)</title></head>
<body>
<p style="color:red">${message}</p>
<% if (session.getAttribute("user") == null) { %>
  <h2>Please log in</h2>
  <form method="post" action="login">
    User name: <input name="username" value="${param.username}"><br>
    Password: <input type="password" name="password"><br>
    <input type="submit" value="Login">
  </form>
<% } else { %>
  <h2>Welcome, ${sessionScope.user.username}!</h2>
  <p>Your role: ${user.role}</p>
  <p>Session id: ${pageContext.session.id}</p>
  <a href="login?logout=1">Logout</a>
<% } %>
</body>
</html>
