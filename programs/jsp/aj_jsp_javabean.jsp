<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP with JavaBeans - jsp:useBean, jsp:setProperty and jsp:getProperty
     The bean class is java/aj_jsp_student_bean.java (package beans). property="*" copies
     every request parameter into the bean property with the same name.
     Deploy: compile the bean into <tomcat>/webapps/csc409/WEB-INF/classes, copy this JSP to
     <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/aj_jsp_javabean.jsp
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<jsp:useBean id="student" class="beans.aj_jsp_student_bean" scope="request" />
<jsp:setProperty name="student" property="*" />
<!DOCTYPE html>
<html>
<body>
<h2>JavaBean demo</h2>
<form method="post">
  Name: <input name="name"> Marks: <input name="marks" size="4">
  <input type="submit" value="Show grade">
</form>
<% if (request.getParameter("name") != null) { %>
  <h3>Bean properties</h3>
  <p>Name: <jsp:getProperty name="student" property="name" /></p>
  <p>Marks: <jsp:getProperty name="student" property="marks" /></p>
  <p>Grade: <jsp:getProperty name="student" property="grade" /></p>
  <p>Program (default value): ${student.program}</p>
  <p>Passed: ${student.passed}</p>
<% } %>
</body>
</html>
