<%-- Course: CSC409 Advanced Java Programming
     Unit 7: Processing Forms with JSP - a simple interest / EMI calculator
     The same page shows the form and, when submitted, validates the parameters and
     prints the result. User input is escaped before it is written into the page.
     Deploy: copy to <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/aj_jsp_form_processing.jsp
--%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%!
    private String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    String name = request.getParameter("name");
    String principalText = request.getParameter("principal");
    String rateText = request.getParameter("rate");
    String yearsText = request.getParameter("years");
    String error = null;
    double principal = 0, rate = 0, emi = 0, interest = 0;
    int years = 0;
    boolean submitted = "POST".equals(request.getMethod());
    if (submitted) {
        try {
            principal = Double.parseDouble(principalText);
            rate = Double.parseDouble(rateText);
            years = Integer.parseInt(yearsText);
            if (principal <= 0 || rate <= 0 || years <= 0) {
                error = "All numbers must be positive.";
            } else {
                interest = principal * rate * years / 100;                 // simple interest
                double r = rate / 12 / 100;                                // monthly rate
                int n = years * 12;
                emi = principal * r * Math.pow(1 + r, n) / (Math.pow(1 + r, n) - 1);
            }
        } catch (NumberFormatException | NullPointerException e) {
            error = "Please enter valid numbers.";
        }
    }
%>
<!DOCTYPE html>
<html>
<body>
<h2>Loan calculator</h2>
<form method="post">
  Name: <input name="name" value="<%= esc(name) %>"><br>
  Principal (Rs): <input name="principal" value="<%= esc(principalText) %>"><br>
  Rate (% per year): <input name="rate" value="<%= esc(rateText) %>"><br>
  Years: <input name="years" value="<%= esc(yearsText) %>"><br>
  <input type="submit" value="Calculate">
</form>
<% if (submitted && error != null) { %>
  <p style="color:red"><%= error %></p>
<% } else if (submitted) { %>
  <h3>Result for <%= esc(name) %></h3>
  <p>Simple interest: Rs <%= String.format("%.2f", interest) %></p>
  <p>Monthly EMI over <%= years * 12 %> months: Rs <%= String.format("%.2f", emi) %></p>
<% } %>
</body>
</html>
