<%-- Course: CSC409 Advanced Java Programming
     Unit 7: Database Access with JSP - list, add and delete products with JDBC
     (Fine for learning; real applications keep JDBC code in servlets/DAO classes.)
     Needs a JDBC driver jar in <tomcat>/webapps/csc409/WEB-INF/lib: h2-2.2.224.jar for the
     URL below, or mysql-connector-j for the MySQL URL in the comment.
     Deploy: copy to <tomcat>/webapps/csc409/ and open http://localhost:8080/csc409/aj_jsp_database.jsp
--%>
<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*" %>
<%!
    static final String URL = "jdbc:h2:mem:store;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/store"
    static final String USER = "sa";
    static final String PASSWORD = "";

    @Override
    public void jspInit() {                         // runs once, like a servlet's init()
        try {
            Class.forName("org.h2.Driver");         // MySQL: com.mysql.cj.jdbc.Driver
            try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
                 Statement st = con.createStatement()) {
                st.executeUpdate("CREATE TABLE IF NOT EXISTS product (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(40), price INT)");
            }
        } catch (Exception e) {
            throw new RuntimeException("Database setup failed", e);
        }
    }

    private String esc(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    String message = "";
    try (Connection con = DriverManager.getConnection(URL, USER, PASSWORD)) {
        String name = request.getParameter("name");
        String price = request.getParameter("price");
        String delete = request.getParameter("delete");
        if (name != null && price != null && !name.trim().isEmpty()) {
            try (PreparedStatement ps = con.prepareStatement("INSERT INTO product (name, price) VALUES (?, ?)")) {
                ps.setString(1, name.trim());
                ps.setInt(2, Integer.parseInt(price.trim()));
                message = ps.executeUpdate() + " product added";
            } catch (NumberFormatException e) {
                message = "Price must be a whole number";
            }
        } else if (delete != null) {
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM product WHERE id = ?")) {
                ps.setInt(1, Integer.parseInt(delete));
                message = ps.executeUpdate() + " product deleted";
            }
        }
%>
<!DOCTYPE html>
<html>
<body>
<h2>Products</h2>
<p><%= message %></p>
<form method="post">Name: <input name="name"> Price: <input name="price" size="6"> <input type="submit" value="Add"></form>
<table border="1">
  <tr><th>Id</th><th>Name</th><th>Price</th><th></th></tr>
<%
        try (Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT id, name, price FROM product ORDER BY id")) {
            while (rs.next()) {
%>
  <tr><td><%= rs.getInt("id") %></td><td><%= esc(rs.getString("name")) %></td><td><%= rs.getInt("price") %></td>
      <td><a href="?delete=<%= rs.getInt("id") %>">delete</a></td></tr>
<%
            }
        }
    } catch (SQLException e) {
        out.println("<p>Database error: " + esc(e.getMessage()) + "</p>");
    }
%>
</table>
</body>
</html>
