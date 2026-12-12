<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP without scriptlets - Expression Language (EL) and the JSTL core tags
     c:set, c:out, c:if, c:choose/c:when/c:otherwise, c:forEach, c:url and EL operators,
     implicit EL objects (param, header, sessionScope) and fmt:formatNumber.
     Needs JSTL 1.2 (jstl-1.2.jar from Maven Central) in <tomcat>/webapps/csc409/WEB-INF/lib.
     Deploy: copy to <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/aj_jsp_jstl_el.jsp?name=Sita&marks=82
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<body>
<h2>EL and JSTL</h2>

<%-- EL reads request parameters with param.x; empty tests for null or "" --%>
<c:set var="name" value="${empty param.name ? 'Guest' : param.name}" />
<p>Hello, <c:out value="${name}" />! (c:out escapes HTML special characters)</p>
<p>EL arithmetic and logic: 7 / 2 = ${7 / 2}, 7 mod 2 = ${7 mod 2}, 3 &gt; 2 is ${3 gt 2}</p>
<p>Your browser: <c:out value="${header['User-Agent']}" /></p>

<c:if test="${not empty param.marks}">
  <c:set var="marks" value="${param.marks + 0}" />
  <p>Marks: ${marks} -
  <c:choose>
    <c:when test="${marks ge 80}">Distinction</c:when>
    <c:when test="${marks ge 60}">First division</c:when>
    <c:when test="${marks ge 40}">Pass</c:when>
    <c:otherwise>Fail</c:otherwise>
  </c:choose>
  </p>
</c:if>

<h3>c:forEach over a list and a range</h3>
<%
    // Data normally comes from a servlet (MVC); here it is put into page scope directly
    pageContext.setAttribute("subjects", java.util.Arrays.asList("Advanced Java", "Data Mining", "Distributed Networking"));
%>
<ol>
  <c:forEach var="s" items="${subjects}" varStatus="st">
    <li>${s} <c:if test="${st.last}">(last)</c:if></li>
  </c:forEach>
</ol>
<p>Squares: <c:forEach var="i" begin="1" end="5">${i * i} </c:forEach></p>

<fmt:setLocale value="en_US" />
<p>Formatted number: <fmt:formatNumber value="1234567.891" type="number" maxFractionDigits="2" /></p>
<p><a href="<c:url value='aj_jsp_jstl_el.jsp'><c:param name='name' value='Ram Bahadur'/><c:param name='marks' value='55'/></c:url>">A link built with c:url</a></p>
</body>
</html>
