<%-- Course: CSC409 Advanced Java Programming
     Unit 7: JSP - a page fragment included by aj_jsp_include_forward.jsp
     Prints the "note" parameter passed with jsp:param (absent for the static include).
     Deploy: copy to <tomcat>/webapps/csc409/ together with aj_jsp_include_forward.jsp
--%>
<div style="background:#eef; padding:4px">
  Footer - CSC409 Advanced Java Programming - note: <%= request.getParameter("note") == null ? "(none)" : request.getParameter("note") %>
</div>
