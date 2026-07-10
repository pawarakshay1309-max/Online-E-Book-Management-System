<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Handle delete request
    String deleteId = request.getParameter("delete");
    if(deleteId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
            PreparedStatement pstmt = conn.prepareStatement("DELETE FROM books WHERE id=?");
            pstmt.setString(1, deleteId);
            pstmt.executeUpdate();
            conn.close();
            response.sendRedirect("adminManageBooks.jsp?deleted=true");
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Books - Admin Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Manage Books</h1>
            </div>
            <nav class="nav">
                <a href="adminDashboard.jsp">Dashboard</a>
                <a href="adminManageBooks.jsp" class="active">Manage Books</a>
                <a href="adminAddBook.jsp">Add Book</a>
                <a href="adminManageUsers.jsp">Manage Users</a>
                <a href="adminReports.jsp">Reports</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <% if("true".equals(request.getParameter("deleted"))) { %>
            <div style="background: #c6f6d5; color: #38a169; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                Book deleted successfully!
            </div>
        <% } %>

        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
            <h3 style="color: white;">All Books</h3>
            <a href="adminAddBook.jsp" class="btn btn-primary">+ Add New Book</a>
        </div>

        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Title</th>
                        <th>Author</th>
                        <th>Category</th>
                        <th>Pages</th>
                        <th>Upload Date</th>
                        <th>Views</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT * FROM books ORDER BY id DESC");
                            
                            while(rs.next()) {
                                int id = rs.getInt("id");
                                String title = rs.getString("title");
                                String author = rs.getString("author");
                                String category = rs.getString("category");
                                int pages = rs.getInt("pages");
                                String uploadDate = rs.getString("upload_date");
                                int views = rs.getInt("views");
                    %>
                    <tr>
                        <td><%= id %></td>
                        <td><%= title %></td>
                        <td><%= author %></td>
                        <td><%= category %></td>
                        <td><%= pages > 0 ? pages : "N/A" %></td>
                        <td><%= uploadDate %></td>
                        <td><%= views %></td>
                        <td>
                            <a href="viewBook.jsp?id=<%= id %>" class="btn btn-secondary" style="padding: 5px 10px; font-size: 12px;">View</a>
                            <a href="adminManageBooks.jsp?delete=<%= id %>" class="btn btn-danger" style="padding: 5px 10px; font-size: 12px;" onclick="return confirm('Are you sure you want to delete this book?')">Delete</a>
                        </td>
                    </tr>
                    <%
                            }
                            conn.close();
                        } catch(Exception e) {
                            e.printStackTrace();
                        }
                    %>
                </tbody>
            </table>
        </div>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>