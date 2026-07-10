<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Get statistics
    int totalUsers = 0;
    int totalBooks = 0;
    int activeSubscriptions = 0;
    int totalViews = 0;
    int totalPagesRead = 0;
    double revenue = 0.0;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
        
        Statement stmt = conn.createStatement();
        
        // Total users
        ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE role='user'");
        if(rs.next()) totalUsers = rs.getInt(1);
        
        // Total books
        rs = stmt.executeQuery("SELECT COUNT(*) FROM books");
        if(rs.next()) totalBooks = rs.getInt(1);
        
        // Active subscriptions
        rs = stmt.executeQuery("SELECT COUNT(*) FROM subscriptions WHERE status='active'");
        if(rs.next()) activeSubscriptions = rs.getInt(1);
        
        // Total views
        rs = stmt.executeQuery("SELECT SUM(views) FROM books");
        if(rs.next()) totalViews = rs.getInt(1);
        
        // Total pages read
        rs = stmt.executeQuery("SELECT SUM(last_page) FROM reading_history");
        if(rs.next()) totalPagesRead = rs.getInt(1);
        
        // Total revenue
        rs = stmt.executeQuery("SELECT SUM(amount) FROM subscriptions");
        if(rs.next()) revenue = rs.getDouble(1);
        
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
    <title>Reports - Admin Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📊 Reports & Analytics</h1>
            </div>
            <nav class="nav">
                <a href="adminDashboard.jsp">Dashboard</a>
                <a href="adminManageBooks.jsp">Manage Books</a>
                <a href="adminAddBook.jsp">Add Book</a>
                <a href="adminManageUsers.jsp">Manage Users</a>
                <a href="adminReports.jsp" class="active">Reports</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <!-- Key Metrics -->
        <section class="stats-grid">
            <div class="stat-card">
                <h3><%= totalUsers %></h3>
                <p>Total Users</p>
            </div>
            <div class="stat-card">
                <h3><%= totalBooks %></h3>
                <p>Total Books</p>
            </div>
            <div class="stat-card">
                <h3><%= activeSubscriptions %></h3>
                <p>Active Subscriptions</p>
            </div>
            <div class="stat-card">
                <h3>&#8377;<%= String.format("%.2f", revenue) %></h3>
                <p>Total Revenue</p>
            </div>
        </section>

        <!-- Reading Statistics -->
        <section style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Reading Statistics</h3>
            <div class="stats-grid">
                <div class="stat-card">
                    <h3><%= totalViews %></h3>
                    <p>Total Book Views</p>
                </div>
                <div class="stat-card">
                    <h3><%= totalPagesRead %></h3>
                    <p>Total Pages Read</p>
                </div>
                <div class="stat-card">
                    <h3><%= totalPagesRead > 0 && totalUsers > 0 ? totalPagesRead / totalUsers : 0 %></h3>
                    <p>Avg Pages per User</p>
                </div>
                <div class="stat-card">
                    <h3><%= totalBooks > 0 ? totalViews / totalBooks : 0 %></h3>
                    <p>Avg Views per Book</p>
                </div>
            </div>
        </section>

        <!-- Top Books -->
        <section style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Most Viewed Books</h3>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Rank</th>
                            <th>Title</th>
                            <th>Author</th>
                            <th>Category</th>
                            <th>Views</th>
                            <th>Downloads</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery("SELECT title, author, category, views, downloads FROM books ORDER BY views DESC LIMIT 10");
                                
                                int rank = 1;
                                while(rs.next()) {
                                    String title = rs.getString("title");
                                    String author = rs.getString("author");
                                    String category = rs.getString("category");
                                    int views = rs.getInt("views");
                                    int downloads = rs.getInt("downloads");
                        %>
                        <tr>
                            <td>#<%= rank++ %></td>
                            <td><%= title %></td>
                            <td><%= author %></td>
                            <td><%= category %></td>
                            <td><%= views %></td>
                            <td><%= downloads %></td>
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

        <!-- Recent Subscriptions -->
        <section style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Recent Subscriptions</h3>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>User ID</th>
                            <th>Plan</th>
                            <th>Amount</th>
                            <th>Start Date</th>
                            <th>End Date</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery("SELECT * FROM subscriptions ORDER BY created_at DESC LIMIT 10");
                                
                                while(rs.next()) {
                                    int uid = rs.getInt("user_id");
                                    String plan = rs.getString("plan");
                                    double amount = rs.getDouble("amount");
                                    String startDate = rs.getString("start_date");
                                    String endDate = rs.getString("end_date");
                                    String status = rs.getString("status");
                        %>
                        <tr>
                            <td><%= uid %></td>
                            <td><%= plan.toUpperCase() %></td>
                            <td>$<%= String.format("%.2f", amount) %></td>
                            <td><%= startDate %></td>
                            <td><%= endDate %></td>
                            <td>
                                <span style="color: <%= "active".equals(status) ? "#48bb78" : "#e53e3e" %>;">
                                    <%= status.toUpperCase() %>
                                </span>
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

        <!-- Category Distribution -->
        <section style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Books by Category</h3>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Category</th>
                            <th>Number of Books</th>
                            <th>Total Views</th>
                            <th>Percentage</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                                Statement stmt = conn.createStatement();
                                ResultSet rs = stmt.executeQuery("SELECT category, COUNT(*) as book_count, SUM(views) as total_views FROM books GROUP BY category ORDER BY book_count DESC");
                                
                                while(rs.next()) {
                                    String category = rs.getString("category");
                                    int bookCount = rs.getInt("book_count");
                                    int totalCatViews = rs.getInt("total_views");
                                    double percentage = totalBooks > 0 ? (bookCount * 100.0 / totalBooks) : 0;
                        %>
                        <tr>
                            <td><%= category %></td>
                            <td><%= bookCount %></td>
                            <td><%= totalCatViews %></td>
                            <td><%= String.format("%.1f", percentage) %>%</td>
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