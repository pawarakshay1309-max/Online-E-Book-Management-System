<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String userRole = (String)session.getAttribute("userRole");
    if(!"admin".equals(userRole)) {
        response.sendRedirect("userDashboard.jsp");
        return;
    }
    
    String userName = (String)session.getAttribute("userName");
    
    // Get stats
    int totalBooks = 0;
    int totalUsers = 0;
    int activeSubscriptions = 0;
    int totalViews = 0;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
        
        Statement stmt = conn.createStatement();
        ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM books");
        if(rs.next()) totalBooks = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE role='user'");
        if(rs.next()) totalUsers = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM subscriptions WHERE status='active'");
        if(rs.next()) activeSubscriptions = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT SUM(views) FROM books");
        if(rs.next()) totalViews = rs.getInt(1);
        
        conn.close();
    } catch(Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Admin Dashboard</h1>
            </div>
            <nav class="nav">
                <a href="adminDashboard.jsp" class="active">Dashboard</a>
                <a href="adminManageBooks.jsp">Manage Books</a>
                <a href="adminAddBook.jsp">Add Book</a>
                <a href="adminManageUsers.jsp">Manage Users</a>
                <a href="adminReports.jsp">Reports</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <div style="background: white; padding: 30px; border-radius: 10px; margin-bottom: 30px;">
            <h2 style="color: #333; margin-bottom: 10px;">Welcome, <%= userName %> (Administrator)</h2>
            <p style="color: #666;">Manage your digital library from this central dashboard</p>
        </div>

        <section class="stats-grid">
            <div class="stat-card">
                <h3><%= totalBooks %></h3>
                <p>Total Books</p>
            </div>
            <div class="stat-card">
                <h3><%= totalUsers %></h3>
                <p>Registered Users</p>
            </div>
            <div class="stat-card">
                <h3><%= activeSubscriptions %></h3>
                <p>Active Subscriptions</p>
            </div>
            <div class="stat-card">
                <h3><%= totalViews %></h3>
                <p>Total Book Views</p>
            </div>
        </section>

        <!-- Quick Actions -->
        <section style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Quick Actions</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px;">
                <a href="adminAddBook.jsp" style="text-decoration: none;">
                    <div style="background: white; padding: 30px; border-radius: 10px; text-align: center; transition: transform 0.3s;">
                        <div style="font-size: 48px; margin-bottom: 10px;">📖</div>
                        <h3 style="color: #333;">Add New Book</h3>
                    </div>
                </a>
                <a href="adminManageBooks.jsp" style="text-decoration: none;">
                    <div style="background: white; padding: 30px; border-radius: 10px; text-align: center; transition: transform 0.3s;">
                        <div style="font-size: 48px; margin-bottom: 10px;">📚</div>
                        <h3 style="color: #333;">Manage Books</h3>
                    </div>
                </a>
                <a href="adminManageUsers.jsp" style="text-decoration: none;">
                    <div style="background: white; padding: 30px; border-radius: 10px; text-align: center; transition: transform 0.3s;">
                        <div style="font-size: 48px; margin-bottom: 10px;">👥</div>
                        <h3 style="color: #333;">Manage Users</h3>
                    </div>
                </a>
                <a href="adminReports.jsp" style="text-decoration: none;">
                    <div style="background: white; padding: 30px; border-radius: 10px; text-align: center; transition: transform 0.3s;">
                        <div style="font-size: 48px; margin-bottom: 10px;">📊</div>
                        <h3 style="color: #333;">View Reports</h3>
                    </div>
                </a>
            </div>
        </section>

        <!-- Recent Books -->
        <section style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Recently Added Books</h3>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Title</th>
                            <th>Author</th>
                            <th>Category</th>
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
                                ResultSet rs = stmt.executeQuery("SELECT * FROM books ORDER BY upload_date DESC LIMIT 5");
                                
                                while(rs.next()) {
                                    int id = rs.getInt("id");
                                    String title = rs.getString("title");
                                    String author = rs.getString("author");
                                    String category = rs.getString("category");
                                    String uploadDate = rs.getString("upload_date");
                                    int views = rs.getInt("views");
                        %>
                        <tr>
                            <td><%= id %></td>
                            <td><%= title %></td>
                            <td><%= author %></td>
                            <td><%= category %></td>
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
        </section>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>