<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String userRole = (String)session.getAttribute("userRole");
    if(!"user".equals(userRole)) {
        response.sendRedirect("adminDashboard.jsp");
        return;
    }
    
    String userName = (String)session.getAttribute("userName");
    String searchQuery = request.getParameter("search");
    String categoryFilter = request.getParameter("category");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Books - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Online EBook Manager</h1>
            </div>
            <nav class="nav">
                <a href="userDashboard.jsp">Dashboard</a>
                <a href="userBooks.jsp" class="active">Browse Books</a>
                <a href="userSubscribe.jsp">Subscription</a>
                <a href="userProfile.jsp">Profile</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <!-- Search and Filter -->
        <div style="background: white; padding: 20px; border-radius: 10px; margin-bottom: 30px;">
            <form method="GET" action="userBooks.jsp" style="display: flex; gap: 10px;">
                <input type="text" name="search" class="form-control" placeholder="Search books by title or author..." value="<%= searchQuery != null ? searchQuery : "" %>" style="flex: 1;">
                <select name="category" class="form-control" style="width: 200px;">
                    <option value="">All Categories</option>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT DISTINCT category FROM books ORDER BY category");
                            while(rs.next()) {
                                String cat = rs.getString("category");
                                String selected = cat.equals(categoryFilter) ? "selected" : "";
                    %>
                                <option value="<%= cat %>" <%= selected %>><%= cat %></option>
                    <%
                            }
                            conn.close();
                        } catch(Exception e) {
                            e.printStackTrace();
                        }
                    %>
                </select>
                <button type="submit" class="btn btn-primary">Search</button>
                <a href="userBooks.jsp" class="btn btn-secondary">Clear</a>
            </form>
        </div>

        <!-- Books Grid -->
        <h3 style="color: white; margin-bottom: 20px;">Available Books</h3>
        <div class="books-grid">
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                    
                    String sql = "SELECT * FROM books WHERE 1=1";
                    if(searchQuery != null && !searchQuery.trim().isEmpty()) {
                        sql += " AND (title LIKE '%" + searchQuery + "%' OR author LIKE '%" + searchQuery + "%')";
                    }
                    if(categoryFilter != null && !categoryFilter.trim().isEmpty()) {
                        sql += " AND category = '" + categoryFilter + "'";
                    }
                    sql += " ORDER BY title";
                    
                    Statement stmt = conn.createStatement();
                    ResultSet rs = stmt.executeQuery(sql);
                    
                    int count = 0;
                    while(rs.next()) {
                        count++;
                        int bookId = rs.getInt("id");
                        String title = rs.getString("title");
                        String author = rs.getString("author");
                        String category = rs.getString("category");
                        String description = rs.getString("description");
            %>
            <div class="book-card">
                <div class="book-cover">
                    <%= title.length() > 30 ? title.substring(0, 30) + "..." : title %>
                </div>
                <div class="book-info">
                    <div class="book-title"><%= title %></div>
                    <div class="book-author">by <%= author %></div>
                    <span class="book-category"><%= category %></span>
                    <% if(description != null && !description.isEmpty()) { %>
                        <p style="color: #666; font-size: 14px; margin: 10px 0;"><%= description.length() > 100 ? description.substring(0, 100) + "..." : description %></p>
                    <% } %>
                    <div class="book-actions">
                        <a href="readBook.jsp?id=<%= bookId %>" class="btn btn-primary" style="padding: 8px 16px; font-size: 14px;">Read Now</a>
                        <a href="viewBook.jsp?id=<%= bookId %>" class="btn btn-secondary" style="padding: 8px 16px; font-size: 14px;">Details</a>
                    </div>
                </div>
            </div>
            <%
                    }
                    if(count == 0) {
            %>
                    <div style="grid-column: 1/-1; text-align: center; padding: 50px; color: white;">
                        <h3>No books found</h3>
                        <p>Try adjusting your search criteria</p>
                    </div>
            <%
                    }
                    conn.close();
                } catch(Exception e) {
                    e.printStackTrace();
                }
            %>
        </div>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>