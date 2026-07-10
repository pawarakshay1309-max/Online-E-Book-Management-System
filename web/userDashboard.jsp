<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String userRole = (String)session.getAttribute("userRole");
    if(!"user".equals(userRole)) {
        response.sendRedirect("adminDashboard.jsp");
        return;
    }
    
    Integer userId = (Integer)session.getAttribute("userId");
    String userName = (String)session.getAttribute("userName");
    String subscriptionPlan = (String)session.getAttribute("subscriptionPlan");
    
    // Get stats
    int totalBooks = 0;
    int readBooks = 0;
    int favoriteCategory = 0;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
        
        Statement stmt = conn.createStatement();
        ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM books");
        if(rs.next()) totalBooks = rs.getInt(1);
        
        PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM reading_history WHERE user_id=?");
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        if(rs.next()) readBooks = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT COUNT(DISTINCT category) FROM books");
        if(rs.next()) favoriteCategory = rs.getInt(1);
        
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
    <title>User Dashboard - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Online EBook Manager</h1>
            </div>
            <nav class="nav">
                <a href="userDashboard.jsp" class="active">Dashboard</a>
                <a href="userBooks.jsp">Browse Books</a>
                <a href="userSubscribe.jsp">Subscription</a>
                <a href="userProfile.jsp">Profile</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <div style="background: white; padding: 30px; border-radius: 10px; margin-bottom: 30px;">
            <h2 style="color: #333; margin-bottom: 10px;">Welcome back, <%= userName %>!</h2>
            <p style="color: #666;">
                Current Plan: 
                <% if("none".equals(subscriptionPlan)) { %>
                    <span style="color: #e53e3e;">No Active Subscription</span>
                <% } else { %>
                    <span style="color: #48bb78;"><%= subscriptionPlan.toUpperCase() %> Plan</span>
                <% } %>
            </p>
        </div>

        <section class="stats-grid">
            <div class="stat-card">
                <h3><%= totalBooks %></h3>
                <p>Total Books Available</p>
            </div>
            <div class="stat-card">
                <h3><%= readBooks %></h3>
                <p>Books You've Read</p>
            </div>
            <div class="stat-card">
                <h3><%= favoriteCategory %></h3>
                <p>Categories Available</p>
            </div>
            <div class="stat-card">
                <h3>24/7</h3>
                <p>Support Available</p>
            </div>
        </section>

        <!-- Recent Books Section -->
        <section style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Recently Added Books</h3>
            <div class="books-grid">
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT * FROM books ORDER BY upload_date DESC LIMIT 4");
                        
                        while(rs.next()) {
                            int bookId = rs.getInt("id");
                            String title = rs.getString("title");
                            String author = rs.getString("author");
                            String category = rs.getString("category");
                %>
                <div class="book-card">
                    <div class="book-cover">
                        <%= title.substring(0, Math.min(title.length(), 20)) %>
                    </div>
                    <div class="book-info">
                        <div class="book-title"><%= title %></div>
                        <div class="book-author">by <%= author %></div>
                        <span class="book-category"><%= category %></span>
                        <div class="book-actions">
                            <a href="readBook.jsp?id=<%= bookId %>" class="btn btn-primary" style="padding: 8px 16px; font-size: 14px;">Read Now</a>
                        </div>
                    </div>
                </div>
                <%
                        }
                        conn.close();
                    } catch(Exception e) {
                        e.printStackTrace();
                    }
                %>
            </div>
        </section>

        <!-- Features Section -->
        <section class="features" style="margin-top: 30px;">
            <div class="feature-card">
                <h3>📱 Read Anywhere</h3>
                <p>Access your library from any device - desktop, tablet, or mobile. Your books follow you everywhere.</p>
            </div>
            <div class="feature-card">
                <h3>⚡ Fast & Secure</h3>
                <p>Quick access to your books with secure authentication and data protection.</p>
            </div>
            <div class="feature-card">
                <h3>🎯 Personalized</h3>
                <p>Get book recommendations based on your reading history and preferences.</p>
            </div>
            <div class="feature-card">
                <h3>💬 24/7 Support</h3>
                <p>Our support team is always here to help you with any questions or issues.</p>
            </div>
        </section>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>