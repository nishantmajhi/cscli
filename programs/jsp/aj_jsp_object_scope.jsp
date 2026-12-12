<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP Object Scope - page, request, session and application scope
     The same counter is kept in all four scopes; reload the page, then open it in a
     second browser (new session) to see which counters restart.
     Deploy: copy to <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/aj_jsp_object_scope.jsp
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%!
    // Increment the Integer stored under "counter" in the given scope
    private int bump(PageContext pc, int scope) {
        Integer c = (Integer) pc.getAttribute("counter", scope);
        int next = (c == null) ? 1 : c + 1;
        pc.setAttribute("counter", next, scope);
        return next;
    }
%>
<%
    int pageCount = bump(pageContext, PageContext.PAGE_SCOPE);           // this page, this request only
    int requestCount = bump(pageContext, PageContext.REQUEST_SCOPE);     // this request (survives forward/include)
    int sessionCount;
    int applicationCount;
    synchronized (session) {
        sessionCount = bump(pageContext, PageContext.SESSION_SCOPE);     // one user, many requests
    }
    synchronized (application) {
        applicationCount = bump(pageContext, PageContext.APPLICATION_SCOPE);  // all users of the web app
    }
%>
<!DOCTYPE html>
<html>
<body>
<h2>Object scopes</h2>
<table border="1">
  <tr><th>Scope</th><th>Lives for</th><th>Counter</th></tr>
  <tr><td>page</td><td>this JSP during one request</td><td><%= pageCount %></td></tr>
  <tr><td>request</td><td>one request, including forwards and includes</td><td><%= requestCount %></td></tr>
  <tr><td>session</td><td>one user until timeout or invalidate()</td><td><%= sessionCount %></td></tr>
  <tr><td>application</td><td>the whole web application until it stops</td><td><%= applicationCount %></td></tr>
</table>
<p>EL looks up a name in page, request, session, then application scope: \${counter} = ${counter}
   (the page-scope value); explicit: \${applicationScope.counter} = ${applicationScope.counter}</p>
</body>
</html>
